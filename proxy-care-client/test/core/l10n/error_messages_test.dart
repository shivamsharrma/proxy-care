import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/error/failure/failure_category.dart';
import 'package:proxy_care_client/core/l10n/error_messages.dart';
import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';

import '../../helpers/backend_api_error.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  group('FailureCategory.of', () {
    final categories = <AppFailure, FailureCategory?>{
      const NetworkFailure(): FailureCategory.network,
      const NetworkFailure.timeout(): FailureCategory.timeout,
      const UnauthorizedFailure(): FailureCategory.unauthenticated,
      const ForbiddenFailure(): FailureCategory.forbidden,
      const NotFoundFailure(): FailureCategory.notFound,
      const ValidationFailure(): FailureCategory.validation,
      const ConflictFailure(): FailureCategory.conflict,
      const BusinessRuleFailure(): FailureCategory.businessRule,
      const RateLimitedFailure(): FailureCategory.rateLimited,
      const ServerFailure(): FailureCategory.server,
      const ServiceUnavailableFailure(): FailureCategory.serviceUnavailable,
      const UnexpectedFailure(): FailureCategory.unknown,
      const CancelledFailure(): null,
    };

    for (final MapEntry(key: failure, value: category) in categories.entries) {
      test('${failure.runtimeType} → $category', () {
        expect(FailureCategory.of(failure), category);
      });
    }
  });

  group('English messages', () {
    test('match the agreed copy', () {
      expect(
        l10n.errorMessage(FailureCategory.network),
        'Unable to connect. Please check your internet connection.',
      );
      expect(
        l10n.errorMessage(FailureCategory.timeout),
        'The request took too long. Please try again.',
      );
      expect(
        l10n.errorMessage(FailureCategory.unauthenticated),
        'Your session has expired. Please sign in again.',
      );
      expect(
        l10n.errorMessage(FailureCategory.forbidden),
        "You don't have permission to perform this action.",
      );
      expect(
        l10n.errorMessage(FailureCategory.notFound),
        'The requested information could not be found.',
      );
      expect(
        l10n.errorMessage(FailureCategory.validation),
        'Please check the entered information.',
      );
      expect(
        l10n.errorMessage(FailureCategory.conflict),
        'This information has changed. Please refresh and try again.',
      );
      expect(
        l10n.errorMessage(FailureCategory.businessRule),
        'This action cannot be completed at the moment.',
      );
      expect(
        l10n.errorMessage(FailureCategory.rateLimited),
        'Too many requests. Please try again later.',
      );
      expect(
        l10n.errorMessage(FailureCategory.server),
        'Something went wrong on our end. Please try again later.',
      );
      expect(
        l10n.errorMessage(FailureCategory.serviceUnavailable),
        'The service is temporarily unavailable. Please try again.',
      );
      expect(
        l10n.errorMessage(FailureCategory.unknown),
        'Something went wrong. Please try again.',
      );
    });

    test('never show the backend message or the cause', () {
      final failure = ServerFailure(
        statusCode: 500,
        apiError: testApiError(
          'INTERNAL_ERROR',
          message: 'NullPointerException at BookingService.java:88',
        ),
        cause: 'stack trace',
      );

      final message = l10n.failureMessage(failure)!;
      expect(message, isNot(contains('NullPointer')));
      expect(message, isNot(contains('stack')));
      expect(message, l10n.errorServer);
    });

    test('a cancelled operation shows nothing', () {
      expect(l10n.failureMessage(const CancelledFailure()), isNull);
    });
  });

  group('field errors', () {
    final failure = ValidationFailure(
      apiError: testApiError(
        'VALIDATION_FAILED',
        fieldErrors: {'email': 'must be a valid email'},
      ),
    );

    test('a rejected field shows the localized message', () {
      expect(l10n.fieldErrorMessage(failure, 'email'), l10n.errorValidation);
    });

    test('other fields and other failures show nothing', () {
      expect(l10n.fieldErrorMessage(failure, 'name'), isNull);
      expect(
        l10n.fieldErrorMessage(const NetworkFailure(), 'email'),
        isNull,
      );
      expect(l10n.fieldErrorMessage(null, 'email'), isNull);
    });
  });
}
