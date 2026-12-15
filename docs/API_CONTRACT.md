# Contrat `/api/v1` attendu par l'application mobile

Le backoffice n'expose pas encore ces routes : ce document décrit ce que le
client mobile envoie et lit aujourd'hui. `test/support/fake_server.dart` en est
une version exécutable.

- Authentification : `Authorization: Bearer <token>` (Sanctum).
- Les identifiants serveur sont des entiers. L'enveloppe `{"data": …}` est acceptée.
- 401 : session expirée. 502/503/504 : serveur indisponible, l'envoi s'arrête.

## POST /auth/login
Envoi : `email`, `password`, `device_name`.
Réponse : `token`, `user {id, organization_id, name, email, role}`, `zones [...]`.
Identifiants refusés : 401, 403 ou 422 avec `message`.

## POST /auth/logout
Révoque le jeton courant.

## GET /sync/pull?last_synced_at=
Sans paramètre : catalogue complet ; ce qui n'y figure pas est retiré de
l'appareil. Avec : uniquement les changements, plus `deleted`.

- `server_time` : renvoyé tel quel au pull suivant.
- `zones`, `surveys`, `subjects` : **listes obligatoires**, même vides.
- `deleted` : `{zone_ids, survey_ids, subject_ids}`.
- `zones[]` : `id, parent_id, name, code, level, coordinates_json`.
- `surveys[]` : `id, organization_id, title, description, domain, survey_type,
  parent_survey_id, status, survey_version_id, version_number,
  schema_snapshot_json, target_submissions, updated_at`. Seuls les statuts
  `active` et `published` acceptent de nouvelles fiches.
- `subjects[]` : `id, local_uuid, organization_id, external_code, display_label,
  subject_type, intervention_zone_id, metadata_json, last_baseline_summary_json`.
- `last_baseline_summary_json` : `{response_id, collected_at, items: [{label, value}]}`.

### schema_snapshot_json
- `sections[]` : `id, code, title, description, order, questions[], conditions[]`.
- `questions[]` : `id, code, type, label, hint, unit, is_required, order,
  options[{value, label, order}], validation_rules_json, formula, conditions[]`.
- `validation_rules_json` : `min, max, min_length, max_length, pattern,
  min_selected, max_selected, min_date, max_date` (date ou `today`),
  `max_accuracy` (mètres), `message`.
- `question_conditions[]` : `source_question_code|id, operator, value, action,
  target_question_code|id` ou `target_section_code|id`, `logic` (`and` par
  défaut, ou `or`). `jump_to` accepte la cible `end` et n'agit que vers l'avant.

Règles à reproduire côté serveur :
- une question sans réponse ne satisfait aucune condition, `not_equals` compris ;
  seul `is_answered` avec `value: false` teste l'absence ;
- les réponses des questions masquées ne sont pas envoyées ;
- une donnée manquante rend un calcul vide. `sum`, `avg`, `min`, `max` ignorent
  les absents ; `coalesce({x}, 0)` donne une valeur par défaut.

Un type, un opérateur ou une formule inconnus font écarter le formulaire, avec
un message dans le journal.

## POST /sync/push
Lots de 20 fiches au plus.

- `subjects[]` : `local_uuid, external_code, display_label, subject_type,
  intervention_zone_id, metadata_json`. À traiter avant les fiches.
- `responses[]` : `client_uuid, survey_id, survey_version_id, subject_id,
  subject_local_uuid, parent_response_id, intervention_zone_id, collected_at`
  (UTC), `gps_lat, gps_lng, gps_accuracy, answers[]`.
- `answers[]` : `question_id, question_code, value_text, value_number,
  value_json, has_attachment`. Booléen : `value_number` 0/1. Choix multiple et
  GPS `{lat, lng, accuracy}` : `value_json`.

Réponse 200, un verdict par élément :
- `subjects[]` : `local_uuid, status, id` (id requis si accepté). Renvoyer l'id
  d'une entité existante la fait fusionner sur l'appareil.
- `responses[]` : `client_uuid, status, id, message, errors {code: [messages]}`.
- `status` : `synced`, `duplicate` ou `validation_error`.

`client_uuid` et `local_uuid` doivent être uniques en base. Un 400, 413, 422 ou
500 global fait découper le lot pour isoler la fiche fautive.

## POST /sync/attachments
Multipart : `client_uuid, question_id, question_code, file` (JPEG). Idempotent sur
`(client_uuid, question_id)`. Tout code 2xx vaut confirmation.
