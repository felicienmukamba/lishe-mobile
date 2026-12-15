import 'dart:async';

import '../../core/services/device_status_service.dart';
import '../local/app_database.dart';
import '../repositories/auth_repository.dart';
import '../repositories/response_repository.dart';
import 'sync_service.dart';

/// Envoi automatique au retour du réseau et après chaque fiche terminée.
class AutoSyncCoordinator {
  AutoSyncCoordinator(
    this._db,
    this._device,
    this._auth,
    this._responses,
    this._sync,
  );

  static const _settingKey = 'auto_sync';

  final AppDatabase _db;
  final DeviceStatusService _device;
  final AuthRepository _auth;
  final ResponseRepository _responses;
  final SyncService _sync;
  StreamSubscription<bool>? _subscription;

  void start() {
    _subscription ??= _device.onlineChanges.listen((online) {
      if (online) unawaited(trigger());
    });
  }

  Future<void> dispose() async => _subscription?.cancel();

  Future<bool> get isEnabled async =>
      await _db.readSetting(_settingKey) != 'off';

  Future<void> setEnabled(bool enabled) async {
    await _db.writeSetting(_settingKey, enabled ? 'on' : 'off');
    if (enabled) unawaited(trigger());
  }

  /// N'envoie que si tout s'y prête ; sinon la fiche attend, en file.
  Future<void> trigger() async {
    if (_sync.activity.value != null || !await isEnabled) return;
    final session = await _auth.currentSession();
    if (session == null || session.isLocked) return;
    if (!await _device.isOnline || await _device.shouldSaveBattery) return;
    if (!await _responses.hasDataToPush()) return;
    await _sync.push();
  }
}
