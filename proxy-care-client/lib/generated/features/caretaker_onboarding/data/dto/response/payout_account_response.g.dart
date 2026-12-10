// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../../../../features/caretaker_onboarding/data/dto/response/payout_account_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PayoutAccountResponse _$PayoutAccountResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PayoutAccountResponse', json, ($checkedConvert) {
  final val = PayoutAccountResponse(
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$BankCheckStatusEnumMap, v),
    ),
    failureReason: $checkedConvert(
      'failureReason',
      (v) => $enumDecodeNullable(_$BankCheckFailureEnumMap, v),
    ),
    accountHolderName: $checkedConvert('accountHolderName', (v) => v as String),
    accountLast4: $checkedConvert('accountLast4', (v) => v as String),
    ifsc: $checkedConvert('ifsc', (v) => v as String),
    bankName: $checkedConvert('bankName', (v) => v as String),
    branch: $checkedConvert('branch', (v) => v as String),
  );
  return val;
});

const _$BankCheckStatusEnumMap = {
  BankCheckStatus.PENDING: 'PENDING',
  BankCheckStatus.VERIFIED: 'VERIFIED',
  BankCheckStatus.FAILED: 'FAILED',
};

const _$BankCheckFailureEnumMap = {
  BankCheckFailure.DEPOSIT_FAILED: 'DEPOSIT_FAILED',
  BankCheckFailure.NAME_MISMATCH: 'NAME_MISMATCH',
  BankCheckFailure.NAME_VERIFICATION_UNAVAILABLE: 'NAME_VERIFICATION_UNAVAILABLE',
};
