import 'dart:typed_data';

/// Uploading a file failed. [cause] is for logs only; it may not hold the
/// file or its path.
final class ObjectStorageException implements Exception {
  /// Creates the exception.
  const ObjectStorageException({this.isNetwork = false, this.cause});

  /// Whether the device could not reach the storage service.
  final bool isNetwork;

  /// The underlying error.
  final Object? cause;

  @override
  String toString() => 'ObjectStorageException(network: $isNetwork)';
}

/// Stores files the app uploads on the person's behalf (the caretaker's
/// profile photo). Pure Dart interface; the identity provider's storage
/// implements it. Throws [ObjectStorageException].
abstract interface class ObjectStorage {
  /// Uploads [bytes] as a new object at [path] in [bucket]. Never
  /// overwrites an existing object.
  Future<void> upload({
    required String bucket,
    required String path,
    required Uint8List bytes,
    required String contentType,
  });
}

/// Storage for a build without identity-provider settings: every upload
/// fails.
final class UnconfiguredObjectStorage implements ObjectStorage {
  /// Creates the storage.
  const UnconfiguredObjectStorage();

  @override
  Future<void> upload({
    required String bucket,
    required String path,
    required Uint8List bytes,
    required String contentType,
  }) async => throw const ObjectStorageException();
}
