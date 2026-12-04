/// Where a signed-in person continues, from their role in this app and
/// their onboarding progress. Each app uses its own three, in order.
enum OnboardingDestination {
  /// User app: no user profile yet (04).
  userProfile,

  /// User app: a profile but no family member yet (05).
  addFamilyMember,

  /// User app: onboarded (B1).
  userHome,

  /// Caretaker app: KYC in progress (C1).
  kycChecklist,

  /// Caretaker app: KYC submitted, decided or blocked (C6).
  underReview,

  /// Caretaker app: approved and active (P1).
  caretakerHome,
}
