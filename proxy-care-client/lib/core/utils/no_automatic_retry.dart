/// Turns off Riverpod's automatic retry of a failed provider (pass it as
/// a provider's `retry:`). Riverpod 3 retries a failed provider by default
/// and keeps it loading meanwhile, so a screen would never show its load
/// error. Screens that show the error with a Retry button use this instead
/// (the network layer already retries GETs on transient errors).
Duration? noAutomaticRetry(int retryCount, Object error) => null;
