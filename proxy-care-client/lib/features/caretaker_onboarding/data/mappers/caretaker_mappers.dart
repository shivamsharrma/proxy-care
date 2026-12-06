import 'package:proxy_care_client/core/formatting/date_time_rules.dart';
import 'package:proxy_care_client/shared/models/indian_mobile_number.dart';
import 'package:proxy_care_client/shared/models/sex.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/bank_branch.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/basic_information.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/caretaker_details.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/marital_status.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/payout_account.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/uploaded_photo.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/caretaker_dto.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/caretaker_request_dtos.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/payout_dtos.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/mappers/onboarding_progress_mapper.dart';

/// Maps `CaretakerResponse`. An unknown sex or marital status is left
/// empty, so the caretaker chooses it again on C2.
extension CaretakerDtoMapper on CaretakerDto {
  /// The domain details.
  CaretakerDetails toEntity() {
    final phone = contactNumber;
    return CaretakerDetails(
      contactNumber: phone == null ? null : IndianMobileNumber.tryParseInternational(phone),
      fullName: fullName,
      sex: _sexOf(sex),
      age: age,
      email: email,
      residentialAddress: residentialAddress,
      occupation: occupation,
      maritalStatus: _maritalStatusOf(maritalStatus),
    );
  }
}

/// Maps `PayoutAccountResponse`.
extension PayoutAccountDtoMapper on PayoutAccountDto {
  /// The domain account.
  PayoutAccount toEntity() {
    final reason = failureReason;
    return PayoutAccount(
      status: bankCheckStatusOf(status),
      failure: reason == null ? null : bankCheckFailureOf(reason),
      accountHolderName: accountHolderName,
      accountLast4: accountLast4,
      ifsc: ifsc,
      bankName: bankName,
      branch: branch,
    );
  }
}

/// Maps `BankBranchResponse`.
extension BankBranchDtoMapper on BankBranchDto {
  /// The domain branch.
  BankBranch toEntity() => BankBranch(ifsc: ifsc, bankName: bankName, branch: branch);
}

/// The `PUT /caretakers/me/basic-information` body for [information].
SaveBasicInformationRequestDto saveBasicInformationRequestOf(BasicInformation information) => SaveBasicInformationRequestDto(
  fullName: information.fullName,
  sex: switch (information.sex) {
    Sex.female => 'FEMALE',
    Sex.male => 'MALE',
    Sex.other => 'OTHER',
  },
  age: information.age,
  email: information.email,
  residentialAddress: information.residentialAddress,
  occupation: information.occupation,
  maritalStatus: switch (information.maritalStatus) {
    MaritalStatus.single => 'SINGLE',
    MaritalStatus.married => 'MARRIED',
    null => null,
  },
);

/// The `PUT /caretakers/me/identity-check` body.
SaveIdentityCheckRequestDto saveIdentityCheckRequestOf(UploadedPhoto photo, DateTime callAt) => SaveIdentityCheckRequestDto(
  photo: PhotoFileRequestDto(
    storagePath: photo.storagePath,
    fileName: photo.fileName,
    mimeType: photo.mimeType,
    sizeBytes: photo.sizeBytes,
  ),
  vkycSlotAt: ApiDateTime.formatInstant(callAt),
);

/// The `PUT /caretakers/me/vkyc-booking` body.
VkycBookingRequestDto vkycBookingRequestOf(DateTime callAt) => VkycBookingRequestDto(vkycSlotAt: ApiDateTime.formatInstant(callAt));

/// The `PUT /caretakers/me/payout-account` body.
SavePayoutAccountRequestDto savePayoutAccountRequestOf(PayoutDetails details) => SavePayoutAccountRequestDto(
  accountHolderName: details.accountHolderName,
  accountNumber: details.accountNumber,
  ifsc: details.ifsc,
);

Sex? _sexOf(String? wire) => switch (wire) {
  'FEMALE' => Sex.female,
  'MALE' => Sex.male,
  'OTHER' => Sex.other,
  _ => null,
};

MaritalStatus? _maritalStatusOf(String? wire) => switch (wire) {
  'SINGLE' => MaritalStatus.single,
  'MARRIED' => MaritalStatus.married,
  _ => null,
};
