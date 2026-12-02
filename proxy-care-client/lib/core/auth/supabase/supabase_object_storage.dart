import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../storage/object_storage.dart';

/// [ObjectStorage] over Supabase Storage, as the signed-in person (the
/// bucket's policies allow each person their own folder only).
///
/// It lives in `core/auth/supabase` because only this folder may use the
/// Supabase SDK (`dependency_rules_test.dart`). The SDK reports no upload
/// progress, so callers show an indeterminate indicator (OQ-9).
final class SupabaseObjectStorage implements ObjectStorage {
  /// Creates the storage over [storageClient].
  const SupabaseObjectStorage(this.storageClient);

  /// The Supabase Storage client.
  final SupabaseStorageClient storageClient;

  @override
  Future<void> upload({
    required String bucket,
    required String path,
    required Uint8List bytes,
    required String contentType,
  }) async {
    try {
      await storageClient
          .from(bucket)
          .uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(contentType: contentType),
          );
    } on StorageException catch (error) {
      throw ObjectStorageException(cause: error.statusCode);
    } on Exception catch (error) {
      throw ObjectStorageException(isNetwork: true, cause: error.runtimeType);
    }
  }
}
