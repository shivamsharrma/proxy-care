# features/caretaker_onboarding

The Caretaker app's KYC onboarding and the P1 Home entry. Specs:
`atdd/test-specs/onboarding/caretaker/` (C1, C2, C4, C5, C6).

| Screen | Route | File |
| --- | --- | --- |
| C1 KYC checklist | `/caretaker/onboarding` | `kyc_checklist_screen.dart` |
| C2 Basic information | `/caretaker/onboarding/basic-information` | `basic_information_screen.dart` |
| C4 Photo & identity check | `/caretaker/onboarding/photo-identity` | `photo_identity_screen.dart` |
| C5 Payout account | `/caretaker/onboarding/payout` | `payout_account_screen.dart` |
| C6 Under review | `/caretaker/under-review` | `under_review_screen.dart` |
| P1 Home (placeholder) | `/caretaker/home` | `caretaker_placeholder_screen.dart` |

## How it fits together

- `CaretakerOnboardingProgress` (session start): ACTIVE → Home; BLOCKED,
  SUBMITTED or COMPLETED → Under review; otherwise the checklist.
- The step screens sit under the checklist's path, so the shared
  onboarding guard treats them as the checklist. `KycStepGuard` (combined
  with it in `lib/app_routes.dart`) uses the latest known progress
  (`kycProgressProvider`): a "To do" step goes to the checklist; once
  submitted, the checklist and its forms go to Under review, except Payout
  account after a failed bank check ("Update bank details").
- A caretaker under review may visit Home (`openEarly` in the caretaker
  journey); relaunching still opens Under review.
- C4 uploads the photo to the `caretaker-photos` bucket at
  `<auth uid>/<uuid>.jpg` through `core/storage`, then saves it with the
  call time. A failed booking keeps the uploaded path and reuses it.
- C5 treats 409 `KYC_STEP_LOCKED` after a submit as submitted. The account
  numbers live only in the screen's state and are dropped when it closes.
- C6 refreshes on open, on return to the app and on pull-to-refresh; no
  timer polling.
- Backend codes are compared as strings (`CaretakerErrorCodes`):
  `BackendErrorCode`'s test pins it to the generic codes.

## Placeholders and provisional decisions

- C4 takes the photo with a live camera only (`core/media`, package
  `camera`); there is no gallery or file-picker path. Camera permission uses
  `permission_handler` on Android/iOS and the browser prompt on web.
- Home (P1) is a placeholder until `service-booking`.
- A rejected application shows the reason, with no Reschedule, no Go to
  home and no Update bank details (OQ-3). No re-apply.
- The time picker offers today and the next 7 days (days with no time left
  are left out).
- Copy is placeholder (spec ASSUMPTION); the Hindi copy is a draft (OQ-8).
