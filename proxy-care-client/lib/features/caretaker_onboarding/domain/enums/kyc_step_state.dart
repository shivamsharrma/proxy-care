/// Where a checklist step stands.
enum KycStepState {
  /// Finished; can be reopened.
  DONE,

  /// The step to do now.
  CURRENT,

  /// Locked until earlier steps are done.
  TODO,
}
