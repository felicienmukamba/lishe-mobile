import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secrets de session, dans le Keystore Android ou le trousseau iOS.
class SecureStore {
  const SecureStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  static const _token = 'auth_token';
  static const _verifier = 'password_verifier';

  Future<String?> readToken() => _storage.read(key: _token);
  Future<void> writeToken(String? value) =>
      _storage.write(key: _token, value: value);

  Future<String?> readVerifier() => _storage.read(key: _verifier);
  Future<void> writeVerifier(String? value) =>
      _storage.write(key: _verifier, value: value);
}
