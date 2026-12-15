import 'package:battery_plus/battery_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';

/// Réseau et batterie de l'appareil.
class DeviceStatusService {
  DeviceStatusService({Connectivity? connectivity, Battery? battery})
    : _connectivity = connectivity ?? Connectivity(),
      _battery = battery ?? Battery();

  static const lowBatteryPercent = 15;

  final Connectivity _connectivity;
  final Battery _battery;

  /// Une interface réseau est active. Ne garantit pas que le serveur réponde.
  Future<bool> get isOnline async =>
      _hasNetwork(await _connectivity.checkConnectivity());

  Stream<bool> get onlineChanges =>
      _connectivity.onConnectivityChanged.map(_hasNetwork).distinct();

  static bool _hasNetwork(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);

  /// Vrai s'il faut économiser l'énergie pour la collecte. Un appareil qui ne
  /// sait pas indiquer son niveau n'est pas bloqué.
  Future<bool> get shouldSaveBattery async {
    try {
      final state = await _battery.batteryState;
      if (state != BatteryState.discharging) return false;
      return await _battery.batteryLevel < lowBatteryPercent ||
          await _battery.isInBatterySaveMode;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
