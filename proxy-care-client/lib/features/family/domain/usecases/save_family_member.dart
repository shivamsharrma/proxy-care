import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/family/domain/entities/patient.dart';
import 'package:proxy_care_client/features/family/domain/entities/user_profile.dart';
import 'package:proxy_care_client/features/family/domain/repositories/user_profile_repository.dart';
import 'package:proxy_care_client/features/family/domain/usecases/user_onboarding_progress.dart';
import 'package:proxy_care_client/features/onboarding/domain/repositories/onboarding_destination_recorder.dart';

/// Adds or edits one family member (05): loads the saved profile, puts the
/// member in its list (an edit replaces the entry with the same id, a new
/// member without an id goes last), saves the whole list and moves the
/// person on.
final class SaveFamilyMember {
  const SaveFamilyMember({required this.userProfileRepository, required this.onboardingDestinationRecorder});

  final UserProfileRepository userProfileRepository;
  final OnboardingDestinationRecorder onboardingDestinationRecorder;

  /// Saves [patient] and returns the saved profile.
  Future<Result<UserProfile>> call(Patient patient) async {
    final fetchedUserProfileResult = await userProfileRepository.fetchUserProfile();
    final saveResult = switch (fetchedUserProfileResult) {
      Failure(:final failure) => Failure<UserProfile>(failure),
      Success(value: null) => const Failure<UserProfile>(_noProfile),
      Success(value: final UserProfile userProfile) => await userProfileRepository.updateUserProfile(
        userProfile.withPatients(patientsWith(patient, userProfile.patients)),
      ),
    };
    if (saveResult case Success(value: final savedProfile)) {
      onboardingDestinationRecorder.reached(UserOnboardingProgress.toOnboardingDestination(savedProfile));
    }
    return saveResult;
  }

  /// [patients] with [patient] in place: replaced by id, or appended when it is new.
  static List<Patient> patientsWith(Patient patient, List<Patient> patients) {
    final patientId = patient.id;
    if (patientId == null) return [...patients, patient];
    return [for (final existing in patients) existing.id == patientId ? patient : existing];
  }

  static const _noProfile = NotFoundFailure();
}
