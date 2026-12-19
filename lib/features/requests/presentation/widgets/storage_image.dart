import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/composition_root.dart';
import '../../../../core/storage/photo_storage.dart';

final _signedUrlProvider = FutureProvider.autoDispose.family<String?, (PhotoBucket, String)>((ref, key) async {
  final result = await ref.watch(photoStorageProvider).signedUrl(key.$1, key.$2);
  return result.valueOrNull;
});

/// Shows a photo from a private bucket through a short-lived signed URL.
class StorageImage extends ConsumerWidget {
  const StorageImage({super.key, required this.bucket, required this.path, this.height = 180});
  final PhotoBucket bucket;
  final String path;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = ref.watch(_signedUrlProvider((bucket, path)));
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: url.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => const Center(child: Icon(Icons.broken_image_outlined)),
          data: (u) => u == null ? const Center(child: Icon(Icons.broken_image_outlined)) : Image.network(u, fit: BoxFit.cover, errorBuilder: (_, _, _) => const Center(child: Icon(Icons.broken_image_outlined))),
        ),
      ),
    );
  }
}
