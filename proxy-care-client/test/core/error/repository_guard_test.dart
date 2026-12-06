import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';
import 'package:mocktail/mocktail.dart';
import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/error/mapping/repository_guard.dart';
import 'package:proxy_care_client/core/error/reporting/crash_reporter.dart';
import 'package:proxy_care_client/core/error/reporting/logger_error_reporter.dart';
import 'package:proxy_care_client/core/logging/app_logger.dart';
import 'package:proxy_care_client/core/logging/package_app_logger.dart';
import 'package:proxy_care_client/shared/models/result.dart';

import '../../helpers/backend_api_error.dart';
import '../../helpers/network_harness.dart';
import '../../mocks/core_mocks.dart';

final _options = RequestOptions(path: '/me');

/// Casting this to `int` is a programming error (a `TypeError`).
const Object _notAnInt = 'seven';

/// Every line the logger wrote.
final class _Capture extends LogOutput {
  final lines = <String>[];

  @override
  void output(OutputEvent event) => lines.addAll(event.lines);
}

/// The development error path: `errorReporterProvider` is a
/// [LoggerErrorReporter] over a [PackageAppLogger] that writes error text
/// (`includeErrorDetails` in development, `core_providers.dart`).
(LoggerErrorReporter, _Capture) _developmentReporter() {
  final capture = _Capture();
  final logger = PackageAppLogger(
    minimumLevel: LogLevel.debug,
    includeErrorDetails: true,
    output: capture,
  );
  return (LoggerErrorReporter(logger, crashReporter: const NoopCrashReporter()), capture);
}

void main() {
  setUpAll(() => registerFallbackValue(StackTrace.empty));

  late MockErrorReporter reporter;
  setUp(() => reporter = MockErrorReporter());

  group('guardResult', () {
    test('wraps the value in a Success', () async {
      final result = await guardResult(() async => 'Kamla', errorReporter: reporter);

      expect(result, const Success('Kamla'));
      verifyZeroInteractions(reporter);
    });

    test('maps a Dio error to a failure without reporting it', () async {
      final result = await guardResult<String>(
        () async => throw DioException(
          requestOptions: _options,
          type: DioExceptionType.connectionError,
        ),
        errorReporter: reporter,
      );

      expect(result.failureOrNull, isA<NetworkFailure>());
      verifyZeroInteractions(reporter);
    });

    test('keeps backend validation errors for the form', () async {
      final result = await guardResult<void>(
        () async => throw DioException(
          requestOptions: _options,
          type: DioExceptionType.badResponse,
          response: Response<Object?>(
            requestOptions: _options,
            statusCode: 400,
            data: apiErrorBody(
              'VALIDATION_FAILED',
              message: 'Validation failed',
              fieldErrors: {'mobile': 'Enter 10 digits'},
              traceId: '4bf92f35',
            ),
          ),
        ),
        errorReporter: reporter,
      );

      final failure = result.failureOrNull! as ValidationFailure;
      expect(failure.fieldErrors.keys, {'mobile'});
      expect(failure.hasErrorFor('mobile'), isTrue);
      expect(failure.hasErrorFor('name'), isFalse);
    });

    test('reports unknown and unreadable-response failures', () async {
      final unknown = await guardResult<void>(
        () async => throw Exception('boom'),
        errorReporter: reporter,
      );
      final unreadable = await guardResult<void>(
        () async => throw const FormatException(),
        errorReporter: reporter,
      );

      expect(unknown.failureOrNull, isA<UnexpectedFailure>());
      expect(unreadable.failureOrNull, isA<ServerFailure>());
      verify(
        () => reporter.report(any(), any(), context: 'repository'),
      ).called(2);
    });

    test('reports a 5xx server failure but not an expected outage', () async {
      Future<Result<void>> failWith(int status) => guardResult<void>(
        () async => throw DioException(
          requestOptions: _options,
          type: DioExceptionType.badResponse,
          response: Response<Object?>(requestOptions: _options, statusCode: status),
        ),
        errorReporter: reporter,
      );

      final server = await failWith(500);
      verify(() => reporter.report(any(), any(), context: 'repository')).called(1);

      final unavailable = await failWith(503);
      final missing = await failWith(404);

      expect(server.failureOrNull, isA<ServerFailure>());
      expect(unavailable.failureOrNull, isA<ServiceUnavailableFailure>());
      expect(missing.failureOrNull, isA<NotFoundFailure>());
      verifyNoMoreInteractions(reporter);
    });

    test('returns a failure thrown inside the action as it is', () async {
      const failure = NotFoundFailure();
      final result = await guardResult<int>(
        () async => const Result<int>.failure(failure).getOrThrow(),
        errorReporter: reporter,
      );

      expect(result.failureOrNull, same(failure));
      verifyZeroInteractions(reporter);
    });

    test('rethrows programming errors instead of hiding them', () async {
      await expectLater(
        guardResult<void>(() async => throw StateError('bug'), errorReporter: reporter),
        throwsStateError,
      );
      await expectLater(
        guardResult<int>(() async => _notAnInt as int, errorReporter: reporter),
        throwsA(isA<TypeError>()),
      );
    });
  });

  group('server error text is never logged', () {
    const serverText = 'Anita Deshmukh is already registered';
    const serverFieldText = 'Anita Deshmukh is not a valid name';

    Future<Result<void>> put(NetworkHarness harness, LoggerErrorReporter r) => guardResult<void>(
      () => harness.client.put(
        '/users/me',
        body: const {},
      ),
      errorReporter: r,
    );

    test(
      'a 400 ApiError is not reported and its text is never logged',
      () async {
        final (reporter, capture) = _developmentReporter();
        final harness = NetworkHarness(
          responses: [
            respondApiError(
              'VALIDATION_FAILED',
              status: 400,
              message: serverText,
              fieldErrors: {'fullName': serverFieldText},
            ),
          ],
        );

        final result = await put(harness, reporter);

        expect(result.failureOrNull, isA<ValidationFailure>());
        expect(capture.lines, isEmpty);
        for (final line in capture.lines) {
          expect(line, isNot(contains('Anita')), reason: line);
        }
      },
    );

    test('a 500 ApiError is reported without the server text', () async {
      final (reporter, capture) = _developmentReporter();
      final harness = NetworkHarness(
        responses: [
          respondApiError('INTERNAL_ERROR', status: 500, message: serverText),
        ],
      );

      final result = await put(harness, reporter);

      expect(result.failureOrNull, isA<ServerFailure>());
      expect(capture.lines, isNotEmpty);
      for (final line in capture.lines) {
        expect(line, isNot(contains('Anita')), reason: line);
      }
    });

    test('a failure reported later never logs the server text', () async {
      final (reporter, capture) = _developmentReporter();
      final harness = NetworkHarness(
        responses: [
          respondApiError(
            'VALIDATION_FAILED',
            status: 400,
            message: serverText,
            fieldErrors: {'fullName': serverFieldText},
          ),
        ],
      );
      final failure = (await put(harness, reporter)).failureOrNull!;

      reporter.report(failure, StackTrace.empty, context: 'zone');

      expect(capture.lines, isNotEmpty);
      for (final line in capture.lines) {
        expect(line, isNot(contains('Anita')), reason: line);
      }
    });
  });
}
