import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../errors/failures.dart';
import '../network/supabase_guard.dart';
import '../result/result.dart';
import 'photo_storage.dart';

final class SupabasePhotoStorage implements PhotoStorage {
  const SupabasePhotoStorage(this._client);
  final SupabaseClient _client;

  @override
  Future<Result<String>> upload(PhotoBucket bucket, Uint8List bytes) => guardCall(() async {
        final uid = _client.auth.currentUser?.id;
        if (uid == null) throw const AuthFailure('Please sign in again.');
        final path = '$uid/${DateTime.now().microsecondsSinceEpoch}.jpg';
        await _client.storage.from(bucket.id).uploadBinary(path, bytes, fileOptions: const FileOptions(contentType: 'image/jpeg'));
        return path;
      });

  @override
  Future<Result<String>> signedUrl(PhotoBucket bucket, String path) =>
      guardCall(() => _client.storage.from(bucket.id).createSignedUrl(path, 3600));
}

final class ImagePickerPhotoPicker implements PhotoPicker {
  const ImagePickerPhotoPicker();

  @override
  Future<Uint8List?> pick({bool camera = false}) async {
    final file = await ImagePicker().pickImage(source: camera ? ImageSource.camera : ImageSource.gallery, maxWidth: 1280, imageQuality: 80);
    return file?.readAsBytes();
  }
}
