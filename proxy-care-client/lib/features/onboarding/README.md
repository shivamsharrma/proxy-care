# features/onboarding

The sign-in and session start shared by both apps. Specs:
`atdd/test-specs/onboarding/shared/` (01, 02, 03 and
`onboarding_navigation_access_control.feature`). Plan:
`.claude/work/onboarding/plan.md`, slices K0–K7.

| Screen | Spec id | Route | Back |
| --- | --- | --- | --- |
| Welcome | 01 | `/welcome` (guest only) | leaves the app |
| Mobile number | 02 | `/sign-in/mobile` (guest only) | Welcome |
| Verify OTP | 03 | `/sign-in/verify` (guest only) | Mobile number |
| Session start | — | `/session` (signed in) | leaves the app |

## Flow

1. Welcome → Mobile number → Verify OTP. The phone number stays in memory
   (`pendingSignInProvider`), never in a route, storage or logs. The
   router's `from` parameter is carried through, so an expired session
   resumes where it left off.
2. A successful verify starts the Supabase session. The router sends the
   signed-in person from the guest-only screens to `/session`.
3. `/session` runs `StartSession`: `PUT /profile/me` with this app's role
   (`AppVariant.role`) and the chosen language, then the app's
   `RoleOnboardingProgress` (User app: `GET /users/me`; Caretaker app:
   `GET /caretakers/me/onboarding`) gives the `OnboardingDestination`.
4. `OnboardingGuard` (installed through `routeGuardContributionProvider`)
   keeps a signed-in person on their path: nothing opens before the
   session start, journey screens ahead of the destination and unknown
   locations go to the destination.

Per-app wiring (journey, progress, router options, guard) is composed in
`lib/app_routes.dart` → `onboardingOverridesFor`.

## Placeholders and provisional decisions

- Terms and Privacy open through `ExternalLinkLauncher`, which opens nothing
  until `url_launcher` is approved and the URLs (`TERMS_URL`,
  `PRIVACY_URL`) exist (OQ-7).
- Value-proposition copy is placeholder (spec ASSUMPTION); the Hindi copy
  is a draft (OQ-8).
- The resend countdown is 30 s (OQ-11); Supabase's minimum interval must
  be set to at most 30 s (human step H6).
