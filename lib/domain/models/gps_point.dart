import 'json_utils.dart';

/// Valeur d'une question `gps`.
class GpsPoint {
  const GpsPoint({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
  });

  final double latitude;
  final double longitude;

  /// Rayon d'incertitude, en mètres.
  final double accuracy;

  Map<String, dynamic> toJson() => {
    'lat': latitude,
    'lng': longitude,
    if (accuracy.isFinite) 'accuracy': accuracy,
  };

  static GpsPoint? fromJson(Map<String, dynamic> json) {
    final lat = asDouble(json['lat']);
    final lng = asDouble(json['lng']);
    if (lat == null || lng == null) return null;
    return GpsPoint(
      latitude: lat,
      longitude: lng,
      accuracy: asDouble(json['accuracy']) ?? double.infinity,
    );
  }
}
