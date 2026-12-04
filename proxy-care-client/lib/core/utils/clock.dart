/// The current time. Injected (`clockProvider`) so time-based behaviour
/// can be tested with a fixed or advancing time.
typedef Clock = DateTime Function();
