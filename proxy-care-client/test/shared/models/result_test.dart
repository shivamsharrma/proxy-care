import 'package:flutter_test/flutter_test.dart';
import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/shared/models/result.dart';

import '../../helpers/backend_api_error.dart';

void main() {
  const offline = NetworkFailure();

  group('success', () {
    const Result<int> result = Result.success(42);

    test('holds the value', () {
      expect(result, isA<Success<int>>());
      expect(result.isSuccess, isTrue);
      expect(result.isFailure, isFalse);
      expect(result.valueOrNull, 42);
      expect(result.failureOrNull, isNull);
      expect(result.getOrThrow(), 42);
    });

    test('folds into the success branch', () {
      expect(
        result.fold(onSuccess: (v) => 'value $v', onFailure: (_) => 'failed'),
        'value 42',
      );
    });
  });

  group('failure', () {
    const Result<int> result = Result.failure(offline);

    test('holds the failure', () {
      expect(result, isA<Failure<int>>());
      expect(result.isFailure, isTrue);
      expect(result.valueOrNull, isNull);
      expect(result.failureOrNull, same(offline));
    });

    test('folds into the failure branch', () {
      expect(
        result.fold(
          onSuccess: (_) => 'value',
          onFailure: (failure) => failure.message,
        ),
        offline.message,
      );
    });

    test('getOrThrow throws the failure itself', () {
      expect(result.getOrThrow, throwsA(same(offline)));
    });
  });

  group('transformations', () {
    test('map transforms a success and keeps the type safe', () {
      const Result<int> result = Success(2);
      final Result<String> mapped = result.map((v) => 'n=$v');

      expect(mapped, const Success('n=2'));
    });

    test('map passes a failure through untouched', () {
      const Result<int> result = Failure(offline);
      final mapped = result.map((v) => v * 2);

      expect(mapped, isA<Failure<int>>());
      expect(mapped.failureOrNull, same(offline));
    });

    test('flatMap chains operations and stops at the first failure', () {
      Result<int> half(int v) => v.isEven ? Success(v ~/ 2) : const Failure(ValidationFailure());

      expect(const Success(8).flatMap(half).flatMap(half), const Success(2));
      expect(
        const Success(6).flatMap(half).flatMap(half).failureOrNull,
        isA<ValidationFailure>(),
      );
      expect(
        const Result<int>.failure(offline).flatMap(half).failureOrNull,
        same(offline),
      );
    });
  });

  test('is handled exhaustively, including failure subtypes', () {
    String describe(Result<int> result) => switch (result) {
      Success(:final value) => 'value $value',
      Failure(failure: ValidationFailure(:final fieldErrors)) => 'invalid ${fieldErrors.keys.join(',')}',
      Failure(failure: BusinessRuleFailure(:final code)) => 'rule: $code',
      Failure(:final failure) => 'failed: ${failure.runtimeType}',
    };

    expect(describe(const Success(1)), 'value 1');
    expect(
      describe(
        Failure(
          ValidationFailure(
            apiError: testApiError(
              'VALIDATION_FAILED',
              fieldErrors: {'mobile': 'Enter 10 digits'},
            ),
          ),
        ),
      ),
      'invalid mobile',
    );
    expect(
      describe(
        Failure(
          BusinessRuleFailure(apiError: testApiError('SLOT_UNAVAILABLE')),
        ),
      ),
      'rule: SLOT_UNAVAILABLE',
    );
    expect(describe(const Failure(offline)), 'failed: NetworkFailure');
  });

  test('compares by value', () {
    expect(const Success(1), const Success(1));
    expect(const Success(1).hashCode, const Success(1).hashCode);
    expect(const Success(1), isNot(const Success(2)));
    expect(const Failure<int>(offline), const Failure<int>(offline));
  });

  test('failures describe themselves without exposing a cause', () {
    final failure = ServerFailure(
      statusCode: 503,
      apiError: testApiError('UPSTREAM', message: 'Anita Deshmukh failed'),
      cause: 'secret detail',
    );

    expect(failure.toString(), 'ServerFailure [UPSTREAM]: ${failure.message}');
    expect(failure.toString(), isNot(contains('secret')));
    expect(failure.toString(), isNot(contains('Anita')));
    expect(failure.isRetryable, isTrue);
    expect(const ServerFailure(statusCode: 409).isRetryable, isFalse);
    expect(offline.isRetryable, isTrue);
  });
}
