/// "450 m" below a kilometre, otherwise "1.2 km".
String formatDistance(double meters) {
  if (meters < 1000) return '${(meters / 10).round() * 10} m';
  final km = meters / 1000;
  return '${km.toStringAsFixed(km < 10 ? 1 : 0)} km';
}

/// "soup_kitchen" / "outForDelivery" -> "Soup kitchen" / "Out for delivery".
String humanize(String raw) {
  final spaced = raw.replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (m) => '${m[1]} ${m[2]}').replaceAll('_', ' ').toLowerCase();
  return spaced.isEmpty ? spaced : spaced[0].toUpperCase() + spaced.substring(1);
}
