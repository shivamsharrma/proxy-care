# core/error

Centralized error handling. See ARCHITECTURE.md, "Errors".

Dependencies point one way: `mapping` → `failure` → `api`, and `mapping` →
`reporting`.

- `api/`: the backend's error contract. Pure Dart.
  - `api_error.dart`: `ApiError` and `ResponseMeta`, mirroring the backend's
    error body; `ApiError.tryParse` returns null for any other body.
  - `api_error_code.dart`: the backend's `ErrorCode` names.
- `failure/`: what repositories return and screens show. Pure Dart; the
  domain uses it.
  - `failure.dart`: sealed application failures (`AppFailure`).
  - `failure_category.dart`: `FailureCategory`, which localized message a failure shows (text
    in `core/l10n`).
- `mapping/`: the infrastructure boundary. Core and data only (it knows Dio).
  - `error_mapper.dart`: `ErrorMapper`, Dio errors and HTTP statuses to
    `AppFailure`.
  - `repository_guard.dart`: `guardResult`, the repository convention.
- `reporting/`: where unhandled errors go.
  - `error_reporter.dart`, `logger_error_reporter.dart`: the interface and
    its logging implementation.
  - `crash_reporter.dart`: vendor-independent `CrashReporter`, privacy-safe
    `CrashReport`, `NoopCrashReporter`.
  - `global_error_handlers.dart`, `error_widget_builder.dart`: framework,
    platform and zone handlers, and the failed-widget fallback.
