import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:proxy_care_client/features/family/data/dto/request/save_app_user_request.dart';
import 'package:proxy_care_client/features/family/data/dto/response/app_user_response.dart';

part '../../../../generated/features/family/data/datasources/app_user_api.g.dart';

/// `/users/me`: the caller's User app profile and family members.
@RestApi()
abstract class AppUserApi {
  factory AppUserApi(Dio dio, {required ParseErrorLogger errorLogger}) = _AppUserApi;

  /// The profile; 404 `APP_USER_NOT_FOUND` when none was saved yet.
  @GET('/users/me')
  Future<AppUserResponse> fetchUserProfile();

  /// Creates the profile; 409 `APP_USER_ALREADY_EXISTS` when one exists.
  @POST('/users/me')
  Future<AppUserResponse> createUserProfile(@Body() SaveAppUserRequest saveAppUserRequest);

  /// Replaces the profile and its family members; 404
  /// `APP_USER_NOT_FOUND` or `PATIENT_NOT_FOUND`.
  @PUT('/users/me')
  Future<AppUserResponse> updateUserProfile(@Body() SaveAppUserRequest saveAppUserRequest);
}
