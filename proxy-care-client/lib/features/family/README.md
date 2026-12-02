# features/family

The User app's onboarding (04 User profile, 05 Add family member, 06 Family
linked) and the B1 Home entry. Specs: `atdd/test-specs/onboarding/user/`.
Plan: `.claude/work/onboarding/plan.md`, slices K8–K11.

| Screen | Spec id | Route | Back |
| --- | --- | --- | --- |
| User profile | 04 | `/onboarding/profile` | leaves the app |
| Add family member | 05 | `/onboarding/family/new` | User profile (first member); Family linked (another member) |
| Edit family member | 05 | `/onboarding/family/:patientId/edit` | Family linked, discarding the changes |
| Family linked | 06 | `/onboarding/family` | leaves the app |
| Home (placeholder) | B1 | `/home` | leaves the app |

Only a patient id (UUID) travels in a route. Names, mobiles, addresses and
health notes are never logged.

## Data

`/users/me` (`AppUserApi`) behind `UserProfileRepository`:

- `GET` → the profile with its patients in the order added; 404
  `APP_USER_NOT_FOUND` means no profile yet (`load` returns null).
- `POST` creates the profile, `PUT` replaces it with the full patient
  list: a patient with an id is edited, one without is added, one left out
  is removed. Ages are JSON ints, mobiles E.164.
- The `/users/me` error codes are compared as raw strings
  (`AppUserErrorCodes`): `BackendErrorCode`'s test pins it to the generic
  codes.

Use cases: `SaveUserProfile` (POST on the first save with no patients, PUT
later keeping the patients; a 409 `APP_USER_ALREADY_EXISTS` falls back to
PUT), `SaveFamilyMember` (reloads, replaces or appends one patient, PUTs
the list), `UserOnboardingProgress` (no profile → 04; no patient → 05;
otherwise Home). Form rules mirror the backend (`domain/rules/`).

## Onboarding progress

After each save the screen records the new destination through
`familyOnboardingRecorderProvider` (wired to the shared onboarding guard in
`lib/app_routes.dart`), so the guard lets the person reach the next screen.
Onboarding is complete once the profile has a family member; "Book a
caretaker" goes to Home.

## Placeholders and provisional decisions

- Home (B1) is a placeholder until `service-booking`.
- Copy is placeholder (spec ASSUMPTION); the Hindi copy is a draft (OQ-8).
- The verified mobile on 04 is the signed-in session's phone number.
- The address on 05 is always typed (the spec has no "lives with me" option).
- Relation, sex (05) and mobility can be cleared by tapping the chosen
  option again, which shows the "Choose …" error.
