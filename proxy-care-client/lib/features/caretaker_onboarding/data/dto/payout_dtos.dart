import 'package:json_annotation/json_annotation.dart';

part 'payout_dtos.g.dart';

/// `PayoutAccountResponse` of `GET` and `PUT /caretakers/me/payout-account`.
@JsonSerializable(createToJson: false)
final class PayoutAccountDto {
  /// Creates the DTO.
  const PayoutAccountDto({
    required this.status,
    this.failureReason,
    required this.accountHolderName,
    required this.accountLast4,
    required this.ifsc,
    required this.bankName,
    required this.branch,
  });

  /// Decodes the response body.
  factory PayoutAccountDto.fromJson(Map<String, dynamic> json) => _$PayoutAccountDtoFromJson(json);

  /// `PENDING`, `VERIFIED` or `FAILED`.
  final String status;

  /// Why the check failed.
  final String? failureReason;

  /// The submitted holder name.
  final String accountHolderName;

  /// The account number's last four digits.
  final String accountLast4;

  /// The IFSC.
  final String ifsc;

  /// The bank's name.
  final String bankName;

  /// The branch name.
  final String branch;
}

/// `BankBranchResponse` of `GET /ifsc/{ifsc}`.
@JsonSerializable(createToJson: false)
final class BankBranchDto {
  /// Creates the DTO.
  const BankBranchDto({required this.ifsc, required this.bankName, required this.branch});

  /// Decodes the response body.
  factory BankBranchDto.fromJson(Map<String, dynamic> json) => _$BankBranchDtoFromJson(json);

  /// The IFSC.
  final String ifsc;

  /// The bank's name.
  final String bankName;

  /// The branch name.
  final String branch;
}
