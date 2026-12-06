import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/basic_information_draft.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/repositories/caretaker_onboarding_repository.dart';

/// C2 Save and continue: validates and normalizes the typed details, then saves them.
final class SaveBasicInformation {
  const SaveBasicInformation(this.caretakerOnboardingRepository);

  final CaretakerOnboardingRepository caretakerOnboardingRepository;

  /// Saves [basicInformationDraft] and returns the new progress. Fails with
  /// [IncompleteInput] while a required field is left, and with
  /// `EmailAlreadyInUse` when another caretaker has the email.
  Future<Result<OnboardingProgress>> call(BasicInformationDraft basicInformationDraft) async {
    final basicInformation = basicInformationDraft.toBasicInformation();
    if (basicInformation == null) return const Failure(IncompleteInput());
    return caretakerOnboardingRepository.saveBasicInformation(basicInformation);
  }
}
