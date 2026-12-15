abstract final class AppConfig {
  /// Par défaut, le `php artisan serve` de la machine hôte vu de l'émulateur
  /// Android. À définir au build :
  /// `--dart-define=API_BASE_URL=https://exemple.org/api/v1`
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );

  /// Petits lots : sur une connexion instable, un échec fait perdre moins.
  static const pushBatchSize = 20;
}
