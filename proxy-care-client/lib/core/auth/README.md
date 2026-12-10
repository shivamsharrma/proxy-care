# core/auth

Authentication infrastructure over Supabase Auth. See AUTHENTICATION.md.

- `authentication_state.dart`: `AuthenticationState` (initializing,
  authenticated, unauthenticated, session expired) and `AuthenticatedUser`.
  Pure Dart.
- `authentication_session.dart`: `AuthenticationSession`, the app-facing
  session interface, `SessionRefreshException`, and the unconfigured session.
- `phone_otp_sign_in.dart`, `phone_otp_exception.dart`: `PhoneOtpSignIn`
  (send and verify an SMS one-time code; a successful verify starts the
  session), `PhoneOtpException` with a `PhoneOtpFailureKind`, and the
  unconfigured sign-in. The phone number and code are never logged.
- `supabase/`: the only code that touches the Supabase SDK: the session
  implementation, phone OTP sign-in, secure `LocalStorage` and PKCE
  storage, initialization, and `SupabaseObjectStorage` (the
  `core/storage` adapter; it lives here because only this folder may use
  the SDK).
- `authorization/`: roles, permissions and decisions (UI hints only).
- `biometric_gate.dart`: optional biometric unlock point (disabled).

No screens and no business rules live here.
