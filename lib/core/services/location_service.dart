import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../../domain/models/gps_point.dart';
import '../errors/app_exception.dart';

class LocationService {
  const LocationService();

  /// Positions successives, de plus en plus précises. Fonctionne sans réseau.
  /// Émet une [LocalException] si le GPS est coupé ou refusé.
  Stream<GpsPoint> positions() async* {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocalException(
        'Le GPS est désactivé. Activez la localisation du téléphone, puis '
        'réessayez.',
      );
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocalException('L\'accès à la position a été refusé.');
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocalException(
        'L\'accès à la position est bloqué. Autorisez-le dans les réglages du '
        'téléphone.',
      );
    }
    final stream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.best),
    );
    await for (final position in stream) {
      yield GpsPoint(
        latitude: position.latitude,
        longitude: position.longitude,
        accuracy: position.accuracy,
      );
    }
  }
}
