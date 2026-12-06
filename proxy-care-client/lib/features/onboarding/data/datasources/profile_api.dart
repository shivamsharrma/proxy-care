import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:proxy_care_client/features/onboarding/data/dto/request/profile_update_request.dart';

part '../../../../generated/features/onboarding/data/datasources/profile_api.g.dart';

/// `/profile/me`: the caller's account profile.
@RestApi()
abstract class ProfileApi {
  factory ProfileApi(Dio dio, {required ParseErrorLogger errorLogger}) = _ProfileApi;

  /// Creates the profile or adds the role, and saves the language. The
  /// response (`ProfileResponse`) is not needed by the app yet.
  @PUT('/profile/me')
  Future<void> updateProfile(@Body() ProfileUpdateRequest profileUpdateRequest);
}
