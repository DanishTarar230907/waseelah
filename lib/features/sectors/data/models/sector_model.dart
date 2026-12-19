import '../../domain/entities/sector.dart';

/// DTO for the `sectors_geo` view (id, code, name, lat, lng).
final class SectorModel {
  const SectorModel({required this.id, required this.code, required this.name, required this.lat, required this.lng});

  factory SectorModel.fromJson(Map<String, dynamic> json) => SectorModel(
        id: json['id'] as String,
        code: json['code'] as String,
        name: json['name'] as String,
        lat: (json['lat'] as num).toDouble(),
        lng: (json['lng'] as num).toDouble(),
      );

  final String id;
  final String code;
  final String name;
  final double lat;
  final double lng;

  Map<String, dynamic> toJson() => {'id': id, 'code': code, 'name': name, 'lat': lat, 'lng': lng};

  Sector toEntity() => Sector(id: id, code: code, name: name, lat: lat, lng: lng);
}
