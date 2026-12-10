import 'package:proxy_care_client/core/auth/authorization/authorization.dart';
import 'package:proxy_care_client/shared/models/app_language.dart';
import 'package:proxy_care_client/features/onboarding/data/dto/request/profile_update_request.dart';

extension RoleRequestMapper on Role {
  ProfileUpdateRequest toProfileUpdateRequest(AppLanguage appLanguage) => ProfileUpdateRequest(
    role: name,
    preferredLanguage: switch (appLanguage) {
      AppLanguage.english => 'EN',
      AppLanguage.hindi => 'HI',
    },
  );
}
