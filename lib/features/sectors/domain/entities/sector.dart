import 'package:equatable/equatable.dart';

/// An Islamabad sector such as F-7, with its approximate centre.
final class Sector extends Equatable {
  const Sector({required this.id, required this.code, required this.name, required this.lat, required this.lng});

  final String id;
  final String code;
  final String name;
  final double lat;
  final double lng;

  @override
  List<Object?> get props => [id, code, name, lat, lng];
}
