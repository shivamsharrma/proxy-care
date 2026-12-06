import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/family/domain/entities/patient.dart';
import 'package:proxy_care_client/features/family/domain/entities/user_profile.dart';
import 'package:proxy_care_client/features/family/domain/repositories/user_profile_repository.dart';

/// Adds or edits one family member (05): loads the saved profile, puts
/// [Patient] in its list (an edit replaces the entry with the same id, a
/// new member without an id goes last) and saves the whole list.
final class SaveFamilyMember {
  /// Creates the use case over [profiles].
  const SaveFamilyMember(this.profiles);

  /// The User app profile.
  final UserProfileRepository profiles;

  /// Saves [member] and returns the saved profile.
  Future<Result<UserProfile>> call(Patient member) async {
    final saved = await profiles.load();
    return switch (saved) {
      Failure(:final failure) => Failure(failure),
      Success(value: null) => const Failure(_noProfile),
      Success(value: final UserProfile current) => profiles.update(current.withPatients(patientsWith(member, current.patients))),
    };
  }

  /// [patients] with [member] in place: replaced by id, or appended when
  /// it is new.
  static List<Patient> patientsWith(Patient member, List<Patient> patients) {
    final id = member.id;
    if (id == null) return [...patients, member];
    return [for (final patient in patients) patient.id == id ? member : patient];
  }

  static const _noProfile = NotFoundFailure();
}
