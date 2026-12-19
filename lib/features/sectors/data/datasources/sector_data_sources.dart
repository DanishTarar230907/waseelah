import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/sector_model.dart';

abstract interface class SectorRemoteDataSource {
  Future<List<SectorModel>> fetchSectors();
}

abstract interface class SectorLocalDataSource {
  List<SectorModel>? readCached();
  Future<void> writeCache(List<SectorModel> sectors);
}

final class SupabaseSectorRemoteDataSource implements SectorRemoteDataSource {
  SupabaseSectorRemoteDataSource(this._client);
  final SupabaseClient _client;

  @override
  Future<List<SectorModel>> fetchSectors() async {
    final rows = await _client.from('sectors_geo').select().order('code');
    return rows.map(SectorModel.fromJson).toList();
  }
}

final class PrefsSectorLocalDataSource implements SectorLocalDataSource {
  PrefsSectorLocalDataSource(this._prefs);
  final SharedPreferences _prefs;
  static const _key = 'cache.sectors.v1';

  @override
  List<SectorModel>? readCached() {
    final raw = _prefs.getString(_key);
    if (raw == null) return null;
    try {
      return (jsonDecode(raw) as List).cast<Map<String, dynamic>>().map(SectorModel.fromJson).toList();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> writeCache(List<SectorModel> sectors) => _prefs.setString(_key, jsonEncode(sectors.map((s) => s.toJson()).toList()));
}
