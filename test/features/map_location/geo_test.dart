import 'package:flutter_test/flutter_test.dart';
import 'package:waseelah/core/utils/format.dart';
import 'package:waseelah/features/map_location/domain/entities/geo_point.dart';

void main() {
  test('haversine F-7 to F-8 is about 1.7 km', () {
    const f7 = GeoPoint(33.7215, 73.0560);
    const f8 = GeoPoint(33.7101, 73.0390);
    final d = f7.distanceTo(f8);
    expect(d, inInclusiveRange(1500, 2300));
  });

  test('distance to self is zero', () => expect(GeoPoint.islamabad.distanceTo(GeoPoint.islamabad), 0));

  test('formatDistance', () {
    expect(formatDistance(450), '450 m');
    expect(formatDistance(1234), '1.2 km');
    expect(formatDistance(12500), '13 km');
  });

  test('humanize', () {
    expect(humanize('outForDelivery'), 'Out for delivery');
    expect(humanize('food_pack'), 'Food pack');
  });
}
