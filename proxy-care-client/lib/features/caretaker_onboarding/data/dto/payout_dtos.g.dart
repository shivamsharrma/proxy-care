// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payout_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PayoutAccountDto _$PayoutAccountDtoFromJson(Map<String, dynamic> json) => PayoutAccountDto(
  status: json['status'] as String,
  failureReason: json['failureReason'] as String?,
  accountHolderName: json['accountHolderName'] as String,
  accountLast4: json['accountLast4'] as String,
  ifsc: json['ifsc'] as String,
  bankName: json['bankName'] as String,
  branch: json['branch'] as String,
);

BankBranchDto _$BankBranchDtoFromJson(Map<String, dynamic> json) => BankBranchDto(
  ifsc: json['ifsc'] as String,
  bankName: json['bankName'] as String,
  branch: json['branch'] as String,
);
