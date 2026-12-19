import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:waseelah/core/errors/failures.dart';
import 'package:waseelah/features/sectors/data/models/sector_model.dart';
import 'package:waseelah/features/sectors/data/repositories/sector_repository_impl.dart';

import '../../support/fakes.dart';

void main() {
  late MockSectorRemote remote;
  late MockSectorLocal local;
  late SectorRepositoryImpl repo;
  const f7 = SectorModel(id: '1', code: 'F-7', name: 'Sector F-7', lat: 33.72, lng: 73.05);

  setUpAll(() => registerFallbackValue(<SectorModel>[]));
  setUp(() {
    remote = MockSectorRemote();
    local = MockSectorLocal();
    repo = SectorRepositoryImpl(remote, local);
    when(() => local.writeCache(any())).thenAnswer((_) async {});
  });

  test('a successful remote read is returned and written to the local cache', () async {
    when(() => remote.fetchSectors()).thenAnswer((_) async => [f7]);
    final r = await repo.getSectors();
    expect(r.valueOrNull?.single.code, 'F-7');
    verify(() => local.writeCache([f7])).called(1);
  });

  test('when offline the cached sectors are used', () async {
    when(() => remote.fetchSectors()).thenThrow(const NetworkFailure());
    when(() => local.readCached()).thenReturn([f7]);
    final r = await repo.getSectors();
    expect(r.valueOrNull?.single.code, 'F-7');
  });

  test('offline with an empty cache surfaces the failure', () async {
    when(() => remote.fetchSectors()).thenThrow(const NetworkFailure());
    when(() => local.readCached()).thenReturn(null);
    final r = await repo.getSectors();
    expect(r.failureOrNull, isA<NetworkFailure>());
  });
}
