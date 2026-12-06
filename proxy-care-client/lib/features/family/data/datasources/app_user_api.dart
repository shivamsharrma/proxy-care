import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:proxy_care_client/features/family/data/dto/app_user_dto.dart';
import 'package:proxy_care_client/features/family/data/dto/save_app_user_request_dto.dart';

part 'app_user_api.g.dart';

/// `/users/me`: the caller's User app profile and family members.
@RestApi()
abstract class AppUserApi {
  /// Creates the API over [dio].
  factory AppUserApi(Dio dio, {ParseErrorLogger? errorLogger}) = _AppUserApi;

  /// The profile; 404 `APP_USER_NOT_FOUND` when none was saved yet.
  @GET('/users/me')
  Future<AppUserDto> fetchMine();

  /// Creates the profile; 409 `APP_USER_ALREADY_EXISTS` when one exists.
  @POST('/users/me')
  Future<AppUserDto> create(@Body() SaveAppUserRequestDto request);

  /// Replaces the profile and its family members; 404
  /// `APP_USER_NOT_FOUND` or `PATIENT_NOT_FOUND`.
  @PUT('/users/me')
  Future<AppUserDto> update(@Body() SaveAppUserRequestDto request);
}
