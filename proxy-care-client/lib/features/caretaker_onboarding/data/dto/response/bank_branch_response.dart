import 'package:json_annotation/json_annotation.dart';

part '../../../../../generated/features/caretaker_onboarding/data/dto/response/bank_branch_response.g.dart';

/// `GET /ifsc/{ifsc}`.
@JsonSerializable(createToJson: false)
final class BankBranchResponse {
  const BankBranchResponse({required this.ifsc, required this.bankName, required this.branch});

  factory BankBranchResponse.fromJson(Map<String, dynamic> json) => _$BankBranchResponseFromJson(json);

  final String ifsc;

  final String bankName;

  final String branch;
}
