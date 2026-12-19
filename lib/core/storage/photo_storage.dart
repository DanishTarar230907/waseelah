import 'dart:typed_data';

import '../result/result.dart';

/// Private Supabase Storage buckets (see migration 0005).
enum PhotoBucket {
  request('request-photos'),
  listing('listing-photos'),
  proof('proof-photos');

  const PhotoBucket(this.id);
  final String id;
}

/// Uploads and reads photos. Pages and use cases depend on this interface, not on Supabase.
abstract interface class PhotoStorage {
  /// Uploads [bytes] to `<userId>/<uuid>.jpg` and returns the stored path.
  Future<Result<String>> upload(PhotoBucket bucket, Uint8List bytes);

  /// Short-lived URL for showing a private photo.
  Future<Result<String>> signedUrl(PhotoBucket bucket, String path);
}

/// Picks a photo from camera or gallery (kept behind an interface so widgets can be tested with a fake).
abstract interface class PhotoPicker {
  Future<Uint8List?> pick({bool camera = false});
}
