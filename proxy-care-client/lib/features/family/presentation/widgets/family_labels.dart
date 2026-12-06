import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/l10n/error_messages.dart';
import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/shared/models/person_name.dart';
import 'package:proxy_care_client/shared/models/sex.dart';
import 'package:proxy_care_client/features/family/domain/entities/mobility_category.dart';
import 'package:proxy_care_client/features/family/domain/entities/relation.dart';
import 'package:proxy_care_client/features/family/domain/rules/age_rule.dart';

/// The family screens' words for their values and rule problems.
extension FamilyLabels on AppLocalizations {
  /// "Female", "Male" or "Other".
  String sexLabel(Sex sex) => switch (sex) {
    Sex.female => familySexFemale,
    Sex.male => familySexMale,
    Sex.other => familySexOther,
  };

  /// "Father", "Mother", …
  String relationLabel(Relation relation) => switch (relation) {
    Relation.father => familyRelationFather,
    Relation.mother => familyRelationMother,
    Relation.spouse => familyRelationSpouse,
    Relation.grandparent => familyRelationGrandparent,
    Relation.sibling => familyRelationSibling,
    Relation.other => familyRelationOther,
  };

  /// "Walks on own", "Wheelchair" or "Bedridden".
  String mobilityLabel(MobilityCategory category) => switch (category) {
    MobilityCategory.ambulatory => familyMobilityAmbulatory,
    MobilityCategory.wheelchair => familyMobilityWheelchair,
    MobilityCategory.bedridden => familyMobilityBedridden,
  };

  /// The message for a name [problem]; [missing] is the form's own "Enter
  /// … full name".
  String nameProblemMessage(PersonNameProblem problem, {required String missing, required int minLength, required int maxLength}) => switch (problem) {
    PersonNameProblem.missing => missing,
    PersonNameProblem.tooShort => familyNameTooShort(minLength),
    PersonNameProblem.tooLong => familyNameTooLong(maxLength),
    PersonNameProblem.invalidCharacters => familyNameInvalid,
  };

  /// The message for an age [problem] under [rule]; [missing] is the
  /// form's own "Enter … age".
  String ageProblemMessage(AgeProblem problem, AgeRule rule, {required String missing}) => switch (problem) {
    AgeProblem.missing => missing,
    AgeProblem.outOfRange => familyAgeOutOfRange(rule.min, rule.max),
  };

  /// The message for a failed save: the spec's "No internet connection…"
  /// when offline, the general message otherwise.
  String? saveFailureMessage(AppFailure failure) => failure is NetworkFailure && !failure.isTimeout ? familyErrorNoInternet : failureMessage(failure);
}
