import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/shared/models/sex.dart';
import 'package:proxy_care_client/features/family/domain/enums/mobility_category.dart';
import 'package:proxy_care_client/features/family/domain/enums/relation.dart';

/// The words the family screens show for their enum values.
extension FamilyValueLabels on AppLocalizations {
  /// "Female", "Male" or "Other".
  String sexLabel(Sex sex) => switch (sex) {
    Sex.FEMALE => familySexFemale,
    Sex.MALE => familySexMale,
    Sex.OTHER => familySexOther,
  };

  /// "Father", "Mother", …
  String relationLabel(Relation relation) => switch (relation) {
    Relation.FATHER => familyRelationFather,
    Relation.MOTHER => familyRelationMother,
    Relation.SPOUSE => familyRelationSpouse,
    Relation.GRANDPARENT => familyRelationGrandparent,
    Relation.SIBLING => familyRelationSibling,
    Relation.OTHER => familyRelationOther,
  };

  /// "Walks on own", "Wheelchair" or "Bedridden".
  String mobilityLabel(MobilityCategory category) => switch (category) {
    MobilityCategory.AMBULATORY => familyMobilityAmbulatory,
    MobilityCategory.WHEELCHAIR => familyMobilityWheelchair,
    MobilityCategory.BEDRIDDEN => familyMobilityBedridden,
  };
}
