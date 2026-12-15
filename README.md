# LISHE Collecte

Application Flutter de collecte de données terrain (MEAL, nutrition), utilisable
entièrement hors ligne. Elle se synchronise avec le backoffice Laravel par
`/api/v1`, selon le [contrat d'API](docs/API_CONTRACT.md).

## Démarrer

```
flutter pub get
dart run tool/mock_server.dart
flutter run
```

Le serveur de test remplace l'API tant qu'elle n'existe pas : n'importe quel
e-mail, mot de passe `secret`. Par défaut, l'application appelle
`http://10.0.2.2:8000/api/v1`, c'est-à-dire le port 8000 de la machine vu de
l'émulateur Android. Pour un autre serveur :

```
flutter build apk --dart-define=API_BASE_URL=https://exemple.org/api/v1
```

Le http en clair n'est autorisé qu'en version debug.

Après une modification de `lib/data/local/tables.dart` :

```
dart run build_runner build
```

Vérifications : `flutter analyze` et `flutter test`.

## Organisation

| Dossier | Rôle |
|---|---|
| `lib/core` | configuration, erreurs, thème, services de l'appareil |
| `lib/domain` | modèles, moteur de formulaire et de formules, sans accès aux données |
| `lib/data/local` | base Drift, correspondance réponse / colonnes |
| `lib/data/remote` | client HTTP |
| `lib/data/repositories` | session, enquêtes, entités, fiches, photos |
| `lib/data/sync` | pull, push, photos, envoi automatique |
| `lib/presentation` | écrans et Cubits |
| `lib/app_services.dart` | assemblage des dépendances |

## Cycle d'une fiche

`draft` → `ready_to_sync` → `syncing` → `synced` ou `error`

- Chaque réponse est enregistrée au plus 600 ms après la saisie, et
  immédiatement si l'application passe en arrière-plan.
- Une fiche n'est `synced` que si le serveur la confirme par son `client_uuid`.
  Un envoi interrompu repasse en `ready_to_sync`.
- Une fiche en erreur garde ses réponses et affiche le motif du serveur.
- Un brouillon se termine avec la version du formulaire dans laquelle il a
  commencé.
- Les photos partent après leur fiche, une par une.

## Sécurité

- Le jeton et l'empreinte du mot de passe (PBKDF2) sont dans le Keystore Android
  ou le trousseau iOS.
- La déconnexion verrouille l'appareil sans effacer les données. Un autre compte
  ne peut s'y connecter qu'une fois toutes les données envoyées.
- **La base SQLite et les photos ne sont pas chiffrées par l'application.** Elles
  dépendent du chiffrement du téléphone : imposez un code de verrouillage.

## Avant la mise en production

- Définir `API_BASE_URL` et la signature de la version release
  (`android/app/build.gradle.kts` signe encore avec la clé de debug).
- Essayer GPS, appareil photo et coupures réseau sur de vrais téléphones.
- Compiler et essayer la version iOS, jamais construite à ce jour.
