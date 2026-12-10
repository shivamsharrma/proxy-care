import 'package:proxy_care_client/core/error/failure/failure.dart';

/// A user profile already exists, so it cannot be created again.
final class UserProfileAlreadyExists extends DomainFailure {
  const UserProfileAlreadyExists() : super('The user profile already exists');
}
