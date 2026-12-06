import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/response/payout_account_response.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/payout_account.dart';

extension PayoutAccountResponseMapper on PayoutAccountResponse {
  PayoutAccount toEntity() => PayoutAccount(
    status: status,
    failure: failureReason,
    accountHolderName: accountHolderName,
    accountLast4: accountLast4,
    ifsc: ifsc,
    bankName: bankName,
    branch: branch,
  );
}
