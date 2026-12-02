import '../../../../core/auth/authorization/authorization.dart';
import '../../../../shared/models/app_language.dart';
import '../dto/profile_update_request_dto.dart';

/// The `PUT /profile/me` body for [role] and [language].
ProfileUpdateRequestDto profileUpdateRequestOf(Role role, AppLanguage language) => ProfileUpdateRequestDto(
  role: role.name,
  preferredLanguage: switch (language) {
    AppLanguage.english => 'EN',
    AppLanguage.hindi => 'HI',
  },
);
