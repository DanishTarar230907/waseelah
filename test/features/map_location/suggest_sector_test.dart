import 'package:flutter_test/flutter_test.dart';
import 'package:waseelah/core/errors/failures.dart';
import 'package:waseelah/core/result/result.dart';
import 'package:waseelah/features/map_location/domain/entities/geo_point.dart';
import 'package:waseelah/features/sectors/domain/entities/sector.dart';
import 'package:waseelah/features/sectors/domain/repositories/sector_repository.dart';
import 'package:waseelah/features/sectors/domain/usecases/suggest_sector.dart';

class _Repo implements SectorRepository {
  _Repo(this.list);
  final List<Sector> list;
  @override
  Future<Result<List<Sector>>> getSectors() async => Success(list);
}

void main() {
  const f7 = Sector(id: '1', code: 'F-7', name: 'F-7', lat: 33.7215, lng: 73.0560);
  const g9 = Sector(id: '2', code: 'G-9', name: 'G-9', lat: 33.6840, lng: 73.0310);
  final useCase = SuggestSector(_Repo(const [f7, g9]));

  test('picks the nearest sector', () async {
    final r = await useCase(const GeoPoint(33.7200, 73.0550));
    expect(r.valueOrNull?.sector.code, 'F-7');
  });

  test('far away is a NotFoundFailure', () async {
    final r = await useCase(const GeoPoint(31.5, 74.3));
    expect(r.failureOrNull, isA<NotFoundFailure>());
  });

  test('invalid coordinates are rejected', () async {
    final r = await useCase(const GeoPoint(200, 0));
    expect(r.failureOrNull, isA<ValidationFailure>());
  });
}
