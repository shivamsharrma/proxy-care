import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/payout_dtos.dart';

part 'ifsc_api.g.dart';

/// `/ifsc`: bank branch lookups (an IFSC alone is not PII, so it may sit in
/// the path).
@RestApi()
abstract class IfscApi {
  /// Creates the API over [dio].
  factory IfscApi(Dio dio, {ParseErrorLogger? errorLogger}) = _IfscApi;

  /// The branch of [ifsc]; 404 `IFSC_NOT_FOUND`.
  @GET('/ifsc/{ifsc}')
  Future<BankBranchDto> fetchBranch(@Path('ifsc') String ifsc);
}
