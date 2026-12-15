import 'package:drift/drift.dart';

import '../../core/errors/app_exception.dart';
import '../../core/services/attachment_store.dart';
import '../../core/services/secure_store.dart';
import '../../core/utils/password_verifier.dart';
import '../../domain/models/user_session.dart';
import '../local/app_database.dart';
import '../local/zone_mapper.dart';
import '../remote/api_models.dart';
import '../remote/lishe_api.dart';
import 'response_repository.dart';

class AuthRepository {
  AuthRepository(
    this._db,
    this._api,
    this._secureStore,
    this._attachments,
    this._responses,
  );

  final AppDatabase _db;
  final LisheApi _api;
  final SecureStore _secureStore;
  final AttachmentStore _attachments;
  final ResponseRepository _responses;

  Stream<UserSession?> watchSession() => _db
      .select(_db.localAuthSession)
      .watchSingleOrNull()
      .map((row) => row == null ? null : _toSession(row));

  Future<UserSession?> currentSession() async {
    final row = await _db.select(_db.localAuthSession).getSingleOrNull();
    return row == null ? null : _toSession(row);
  }

  /// Connexion en ligne, avec repli sur le déverrouillage local sans réseau.
  Future<void> login(String email, String password) async {
    final LoginResult result;
    try {
      result = await _api.login(email: email.trim(), password: password);
    } on NetworkException {
      return _unlockOffline(email, password);
    }

    final previous = await currentSession();
    if (previous != null && previous.userId != result.userId) {
      final unsynced = await _responses.countUnsynced();
      if (unsynced > 0) {
        // Ces fiches seraient envoyées au nom d'un autre, ou perdues.
        try {
          await _api.logout(token: result.token);
        } on AppException {
          // Le jeton refusé ici expirera de lui-même.
        }
        throw AuthException(
          'Cet appareil contient $unsynced élément(s) non synchronisé(s) de '
          '${previous.name}. ${previous.name} doit d\'abord se connecter et '
          'synchroniser.',
        );
      }
      await _db.wipeUserData();
      await _attachments.deleteAll();
    }

    await _secureStore.writeToken(result.token);
    await _secureStore.writeVerifier(await PasswordVerifier.create(password));
    await _db.transaction(() async {
      await _db
          .into(_db.localAuthSession)
          .insertOnConflictUpdate(
            LocalAuthSessionCompanion.insert(
              userId: Value(result.userId),
              organizationId: Value(result.organizationId),
              name: result.name,
              email: result.email,
              role: result.role,
              isLocked: const Value(false),
            ),
          );
      await _db.batch(
        (b) => b.insertAllOnConflictUpdate(
          _db.localZones,
          result.zones.map(zoneFromJson),
        ),
      );
    });
  }

  Future<void> _unlockOffline(String email, String password) async {
    final session = await currentSession();
    final verifier = await _secureStore.readVerifier();
    if (session == null || verifier == null) {
      throw const AuthException(
        'La première connexion sur cet appareil nécessite internet.',
      );
    }
    final matches =
        session.email.toLowerCase() == email.trim().toLowerCase() &&
        await PasswordVerifier.verify(password, verifier);
    if (!matches) {
      throw AuthException(
        'Hors ligne, seul le compte ${session.email} peut déverrouiller cet '
        'appareil, avec son dernier mot de passe connu.',
      );
    }
    await _setLocked(false);
  }

  /// Révoque le jeton si le serveur répond ; dans tous les cas, verrouille
  /// l'appareil sans effacer les données collectées.
  Future<void> logout() async {
    try {
      await _api.logout();
      await _secureStore.writeToken(null);
    } on SessionExpiredException {
      await _secureStore.writeToken(null);
    } on AppException {
      // Hors ligne : le jeton reste dans le coffre, inutilisé tant que
      // l'appareil est verrouillé.
    }
    await _setLocked(true);
  }

  Future<void> _setLocked(bool locked) => _db
      .update(_db.localAuthSession)
      .write(LocalAuthSessionCompanion(isLocked: Value(locked)));

  static UserSession _toSession(AuthSessionRow row) => UserSession(
    userId: row.userId,
    organizationId: row.organizationId,
    name: row.name,
    email: row.email,
    role: row.role,
    isLocked: row.isLocked,
    lastPullAt: row.lastPullAt,
  );
}
