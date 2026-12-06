import 'package:proxy_care_client/core/auth/authorization/authorization.dart';
import 'package:proxy_care_client/shared/models/app_language.dart';
import 'package:proxy_care_client/features/onboarding/data/dto/profile_update_request_dto.dart';

/// The `PUT /profile/me` body for [role] and [language].
ProfileUpdateRequestDto profileUpdateRequestOf(Role role, AppLanguage language) => ProfileUpdateRequestDto(
  role: role.name,
  preferredLanguage: switch (language) {
    AppLanguage.english => 'EN',
    AppLanguage.hindi => 'HI',
  },
);
