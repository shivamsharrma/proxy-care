import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/request/save_payout_account_request.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/payout_account.dart';

extension PayoutDetailsRequestMapper on PayoutDetails {
  SavePayoutAccountRequest toSavePayoutAccountRequest() => SavePayoutAccountRequest(
    accountHolderName: accountHolderName,
    accountNumber: accountNumber,
    ifsc: ifsc,
  );
}
