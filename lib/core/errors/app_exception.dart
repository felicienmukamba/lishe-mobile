/// Erreur attendue, dont [message] peut être montré à l'utilisateur.
sealed class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Serveur injoignable : pas de réseau, DNS, délai dépassé, passerelle HS.
class NetworkException extends AppException {
  const NetworkException([
    super.message =
        'Pas de connexion au serveur. Vos données restent '
        'enregistrées sur cet appareil.',
  ]);
}

/// Jeton absent, expiré ou révoqué.
class SessionExpiredException extends AppException {
  const SessionExpiredException([
    super.message =
        'Session expirée : reconnectez-vous en ligne pour '
        'synchroniser. Vos données sont conservées.',
  ]);
}

/// Réponse HTTP d'erreur du serveur.
class ServerException extends AppException {
  const ServerException(this.statusCode, super.message);
  final int statusCode;
}

/// Réponse reçue, mais qui ne respecte pas le contrat d'API.
class ProtocolException extends AppException {
  const ProtocolException(String detail)
    : super('Réponse du serveur inattendue : $detail');
}

class AuthException extends AppException {
  const AuthException(super.message);
}

/// Opération refusée par une règle locale (fiche verrouillée, GPS coupé…).
class LocalException extends AppException {
  const LocalException(super.message);
}
