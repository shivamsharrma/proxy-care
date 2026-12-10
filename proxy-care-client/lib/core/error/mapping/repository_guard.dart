import '../../../shared/models/result.dart';
import 'error_mapper.dart';
import '../reporting/error_reporter.dart';
import '../failure/failure.dart';

/// Runs a repository operation and returns its [Result]:
///
/// * a value becomes a [Success];
/// * an [Exception] is mapped by [ErrorMapper];
///   unexpected ones are also sent to [errorReporter];
/// * an [Error] is a programming error and is rethrown to the global handlers.
Future<Result<T>> guardResult<T>(
  Future<T> Function() action, {
  required ErrorReporter errorReporter,
}) async {
  try {
    return Success(await action());
  } on Exception catch (error, stackTrace) {
    final appFailure = ErrorMapper.map(error);
    if (appFailure is UnexpectedFailure || appFailure is ServerFailure) {
      errorReporter.report(error, stackTrace, context: 'repository');
    }
    return Failure(appFailure);
  }
}

/// Gives a repository [guard], which runs an operation through [guardResult] and reports unexpected failures to [errorReporter].
mixin GuardedRepository {
  ErrorReporter get errorReporter;

  Future<Result<T>> guard<T>(Future<T> Function() operation) => guardResult(operation, errorReporter: errorReporter);
}
