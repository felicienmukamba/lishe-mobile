import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

/// Secrets de session, dans le Keystore Android ou le trousseau iOS.
class SecureStore {
  const SecureStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  static const _token = 'auth_token';
  static const _verifier = 'password_verifier';
  static const _deviceId = 'device_id';

  Future<String?> readToken() => _storage.read(key: _token);
  Future<void> writeToken(String? value) =>
      _storage.write(key: _token, value: value);

  Future<String?> readVerifier() => _storage.read(key: _verifier);
  Future<void> writeVerifier(String? value) =>
      _storage.write(key: _verifier, value: value);

  /// Identifiant de cet appareil, créé une fois : le serveur garde un jeton par
  /// appareil et journalise les synchronisations sous ce nom.
  Future<String> deviceId() async {
    final known = await _storage.read(key: _deviceId);
    if (known != null) return known;
    final id = '${Platform.operatingSystem}-${const Uuid().v4()}';
    await _storage.write(key: _deviceId, value: id);
    return id;
  }
}
