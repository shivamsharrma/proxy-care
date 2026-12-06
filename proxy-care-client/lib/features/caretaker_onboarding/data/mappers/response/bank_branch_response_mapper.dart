import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/response/bank_branch_response.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/bank_branch.dart';

extension BankBranchResponseMapper on BankBranchResponse {
  BankBranch toEntity() => BankBranch(ifsc: ifsc, bankName: bankName, branch: branch);
}
