import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:proxy_care_client/features/onboarding/data/dto/profile_update_request_dto.dart';

part 'profile_api.g.dart';

/// `/profile/me`: the caller's account profile.
@RestApi()
abstract class ProfileApi {
  /// Creates the API over [dio].
  factory ProfileApi(Dio dio, {ParseErrorLogger? errorLogger}) = _ProfileApi;

  /// Creates the profile or adds the role, and saves the language. The
  /// response (`ProfileResponse`) is not needed by the app yet.
  @PUT('/profile/me')
  Future<void> updateMine(@Body() ProfileUpdateRequestDto request);
}
