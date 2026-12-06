import 'package:json_annotation/json_annotation.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/bank_check_failure.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/bank_check_status.dart';

part '../../../../../generated/features/caretaker_onboarding/data/dto/response/payout_account_response.g.dart';

/// `GET` and `PUT /caretakers/me/payout-account`.
@JsonSerializable(createToJson: false, checked: true)
final class PayoutAccountResponse {
  const PayoutAccountResponse({
    required this.status,
    this.failureReason,
    required this.accountHolderName,
    required this.accountLast4,
    required this.ifsc,
    required this.bankName,
    required this.branch,
  });

  factory PayoutAccountResponse.fromJson(Map<String, dynamic> json) => _$PayoutAccountResponseFromJson(json);

  final BankCheckStatus status;

  final BankCheckFailure? failureReason;

  final String accountHolderName;

  final String accountLast4;

  final String ifsc;

  final String bankName;

  final String branch;
}
