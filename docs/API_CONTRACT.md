# API `/api/v1` vue par l'application mobile

La référence est le code du backoffice (`app/Http/Controllers/Api/V1`,
`app/Services/OfflineSyncService.php`, `app/Support/Forms`). Ce document résume
ce que le client mobile envoie, lit et suppose. `test/support/fake_server.dart`
en est une version exécutable, et `test/e2e/real_api_test.dart` la confronte au
vrai serveur.

- Authentification : `Authorization: Bearer <token>` (Sanctum).
- 401 : session expirée, rien n'est perdu. 429 : l'application attend
  `Retry-After` (60 s au plus) puis réessaie une fois.

## POST /auth/login
Envoi : `email`, `password`, `device_id` (généré une fois par installation).
Réponse : `token`, `user {id, name, email, phone, role, organization,
intervention_zone_ids}`. Refus : 422 (identifiants), 403 (compte sans accès
mobile), 429 (trop d'essais).

## POST /auth/logout
Révoque le jeton courant.

## GET /sync/pull?last_synced_at=
- `server_time` : renvoyé tel quel au pull suivant.
- `surveys[]` : nouveautés ; `active_survey_ids[]` : liste complète. Une enquête
  absente de cette liste est retirée de l'appareil.
- `intervention_zones[]` : toujours la liste complète.
- `subjects[]` : `id, external_code, display_label, subject_type,
  intervention_zone_id, metadata, history[{client_uuid, survey_id, collected_at}],
  previous_collection`.
- `previous_collection` : `null` ou `{client_uuid, survey_id, collected_at,
  items[{code, label, value}]}`, valeurs déjà mises en forme. `history` peut
  contenir une collecte plus récente : l'application n'en montre alors que la
  date.
- `response_statuses[]` : `client_uuid, review_status, review_comment,
  subject_external_code`. Une fiche
  `rejected` redevient modifiable sur le téléphone, avec le commentaire.

### Formulaire (`surveys[].version.schema`)
`schema_format` vaut 1 ; un format plus récent, un type ou une formule inconnus
font écarter le formulaire, avec un message dans le journal.

Le moteur Dart reproduit `FormEngine.php` et `FormulaEvaluator.php`. **Toute
modification de l'un doit être reportée dans l'autre**, sinon le serveur
refusera des fiches que le téléphone juge valides.
- Une condition est portée par la question qu'elle affecte, y compris pour
  `jump_to` (la question porteuse est l'arrivée du saut).
- ET à l'intérieur d'un `logic_group`, OU entre les groupes.
- Une question sans réponse ne satisfait que `not_equals`.
- Une donnée manquante rend un calcul vide, sauf dans `sum` et `coalesce`.
- Dans un calcul, un choix vaut son `score_weight`.

## POST /sync/push
`batch[]` : `client_uuid, survey_id, survey_version_id, intervention_zone_id`
(obligatoire), `collected_at` (avec décalage horaire : son
jour local est le « today » des règles de date), `is_correction, gps
{lat, lng, accuracy}, subject {external_code, display_label, subject_type},
answers[{form_question_id, value}]`.

Le serveur crée ou retrouve l'entité par `external_code` et rattache lui-même le
suivi à l'évaluation de base. Sans code saisi, le téléphone en génère un
(`TEL-` suivi de 12 caractères).

Si le code appartient déjà à une personne de nom nettement différent, la fiche
est acceptée et marquée `flagged`. Le téléphone garde les deux entités séparées
jusqu'à la décision du superviseur, puis suit `subject_external_code`.

`results[].status` :
- `synced`, `duplicate` : fiche confirmée ;
- `validation_error` : fiche à corriger, motifs dans `errors` ;
- `server_error` : fiche renvoyée plus tard.

## POST /sync/attachments
Multipart : `client_uuid, form_question_id, file` (JPEG, PNG ou WebP, 10 Mo au
plus), après la fiche. Tout code 2xx vaut confirmation.
