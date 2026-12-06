import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/response/bank_branch_response.dart';

part '../../../../generated/features/caretaker_onboarding/data/datasources/ifsc_api.g.dart';

/// `/ifsc`: bank branch lookups (an IFSC alone is not PII, so it may sit in
/// the path).
@RestApi()
abstract class IfscApi {
  factory IfscApi(Dio dio, {required ParseErrorLogger errorLogger}) = _IfscApi;

  /// The branch of [ifsc]; 404 `IFSC_NOT_FOUND`.
  @GET('/ifsc/{ifsc}')
  Future<BankBranchResponse> fetchBranch(@Path('ifsc') String ifsc);
}
