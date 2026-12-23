import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Uploads files to Supabase Storage and gives short-lived links to read
/// them. The buckets are private: a file is read through a signed link.
class StorageFiles {
  StorageFiles(this._client);

  final SupabaseClient _client;

  /// Buckets used by the staff app.
  static const String gateCaptures = 'gate-captures';
  static const String handoverAudio = 'handover-audio';
  static const String maintenance = 'maintenance';
  static const String foundItems = 'found-items'; //
  static const String idDocuments = 'id-documents'; //
  static const String listings = 'listings'; //
  static const String announcements = 'announcements'; //
  static const String receipts = 'receipts'; //

  /// Uploads [bytes] to [path] in [bucket] and returns the path.
  Future<String> upload({
    required String bucket,
    required String path,
    required Uint8List bytes,
    required String contentType,
  }) async {
    await _client.storage.from(bucket).uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: contentType),
        );
    return path;
  }

  /// A link to read [path] for [expiresInSeconds] (one hour by default).
  Future<String> signedUrl({
    required String bucket,
    required String path,
    int expiresInSeconds = 3600,
  }) =>
      _client.storage.from(bucket).createSignedUrl(path, expiresInSeconds);
}
