/// How a family member moves around; it decides the kind of help and ride a
/// booking needs.
enum MobilityCategory {
  /// Walks on their own.
  ambulatory,

  /// Uses a wheelchair.
  wheelchair,

  /// Bedridden.
  bedridden,
}
