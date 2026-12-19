import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/composition_root.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/sector.dart';

/// All sectors (cached locally for offline use). Throws the [Failure] so widgets can show an error + retry.
final sectorsProvider = FutureProvider<List<Sector>>((ref) async {
  final result = await ref.watch(getSectorsProvider)(const NoParams());
  return switch (result) {
    Success(:final value) => value,
    Err(:final failure) => throw failure,
  };
});
