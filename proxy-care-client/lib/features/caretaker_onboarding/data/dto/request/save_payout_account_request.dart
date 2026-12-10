import 'package:json_annotation/json_annotation.dart';

part '../../../../../generated/features/caretaker_onboarding/data/dto/request/save_payout_account_request.g.dart';

/// `PUT /caretakers/me/payout-account`.
///
/// PII: the holder name and account number; never log it.
@JsonSerializable(createFactory: false)
final class SavePayoutAccountRequest {
  const SavePayoutAccountRequest({required this.accountHolderName, required this.accountNumber, required this.ifsc});

  /// 2–80 characters, trimmed.
  final String accountHolderName;

  /// 9–18 digits.
  final String accountNumber;

  /// Upper-case.
  final String ifsc;

  Map<String, dynamic> toJson() => _$SavePayoutAccountRequestToJson(this);

  @override
  String toString() => 'SavePayoutAccountRequest($ifsc)';
}
