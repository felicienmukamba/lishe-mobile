import 'package:drift/drift.dart';

// Les identifiants serveur sont des bigint Laravel ; les identifiants créés sur
// l'appareil sont des UUID v4.

/// Au plus une ligne : le profil connu de cet appareil. Le jeton et l'empreinte
/// du mot de passe sont dans flutter_secure_storage, jamais ici.
@DataClassName('AuthSessionRow')
class LocalAuthSession extends Table {
  IntColumn get userId => integer()();
  IntColumn get organizationId => integer().nullable()();
  TextColumn get name => text()();
  TextColumn get email => text()();
  TextColumn get role => text()();

  /// Heure (appareil) du dernier téléchargement réussi, pour l'affichage.
  DateTimeColumn get lastPullAt => dateTime().nullable()();

  /// `server_time` du dernier pull, renvoyé tel quel dans `last_synced_at` :
  /// l'horloge du téléphone n'est pas fiable sur le terrain.
  TextColumn get lastPullCursor => text().nullable()();
  BoolColumn get isLocked => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {userId};
}

@DataClassName('ZoneRow')
class LocalZones extends Table {
  IntColumn get id => integer()();
  IntColumn get parentId => integer().nullable()();
  TextColumn get name => text()();
  TextColumn get code => text().nullable()();
  TextColumn get level => text().nullable()();
  TextColumn get coordinatesJson => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SurveyRow')
class LocalSurveys extends Table {
  IntColumn get id => integer()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  TextColumn get domain => text().nullable()();
  TextColumn get surveyType => text()();
  IntColumn get parentSurveyId => integer().nullable()();

  /// Version proposée aux nouvelles fiches.
  IntColumn get surveyVersionId => integer()();
  IntColumn get versionNumber => integer()();
  TextColumn get schemaSnapshotJson => text()();
  IntColumn get targetSubmissions => integer().nullable()();

  /// Type proposé pour les nouvelles entités (`settings.subject_type`).
  TextColumn get subjectType => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Versions de formulaire encore utiles. Un brouillon commencé en v1 doit se
/// terminer en v1, même si la v2 a été téléchargée entre-temps ou si l'enquête
/// a été retirée.
@DataClassName('SurveyVersionRow')
class LocalSurveyVersions extends Table {
  IntColumn get id => integer()();
  IntColumn get surveyId => integer()();
  TextColumn get surveyTitle => text()();
  TextColumn get schemaSnapshotJson => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SubjectRow')
@TableIndex(name: 'idx_subjects_server_id', columns: {#id}, unique: true)
@TableIndex(name: 'idx_subjects_zone', columns: {#interventionZoneId})
@TableIndex(name: 'idx_subjects_code', columns: {#externalCode})
class LocalSubjects extends Table {
  IntColumn get id => integer().nullable()();

  /// Clé locale : UUID v4 si créé sur un appareil, sinon `srv-<id>`.
  TextColumn get localUuid => text()();

  /// Identifie l'entité pour le serveur, qui y rattache les fiches reçues.
  TextColumn get externalCode => text()();
  TextColumn get displayLabel => text()();
  TextColumn get subjectType => text()();
  IntColumn get interventionZoneId => integer().nullable()();
  TextColumn get metadataJson => text().nullable()();

  /// Collectes déjà connues du serveur : `[{client_uuid, collected_at, items}]`.
  /// `items` n'est présent que sur celle dont le serveur rappelle les valeurs.
  TextColumn get historyJson => text().nullable()();

  /// Faux tant que la première fiche de cette entité n'est pas reçue : le
  /// serveur crée les entités à partir des fiches.
  BoolColumn get isSynced => boolean()();

  /// Code + nom en minuscules sans accents, pour la recherche.
  TextColumn get searchText => text()();

  @override
  Set<Column> get primaryKey => {localUuid};
}

@DataClassName('ResponseRow')
@TableIndex(name: 'idx_responses_status', columns: {#syncStatus})
class LocalResponses extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get clientUuid => text().unique()();
  IntColumn get surveyId => integer()();
  IntColumn get surveyVersionId =>
      integer().references(LocalSurveyVersions, #id)();
  TextColumn get subjectLocalUuid =>
      text().nullable().references(LocalSubjects, #localUuid)();
  IntColumn get interventionZoneId => integer().nullable()();
  DateTimeColumn get collectedAt => dateTime()();
  DateTimeColumn get syncedAt => dateTime().nullable()();
  RealColumn get gpsLat => real().nullable()();
  RealColumn get gpsLng => real().nullable()();
  RealColumn get gpsAccuracy => real().nullable()();

  /// `draft`, `ready_to_sync`, `syncing`, `synced` ou `error`.
  TextColumn get syncStatus => text()();
  TextColumn get syncErrorMessage => text().nullable()();

  /// Fiche rejetée par un superviseur, à renvoyer comme correction.
  BoolColumn get isCorrection => boolean().withDefault(const Constant(false))();

  /// Section ouverte en dernier, pour reprendre au même endroit.
  IntColumn get lastSectionIndex => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();
}

@DataClassName('AnswerRow')
class LocalAnswers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get responseClientUuid => text().references(
    LocalResponses,
    #clientUuid,
    onDelete: KeyAction.cascade,
  )();
  IntColumn get questionId => integer()();
  TextColumn get questionCode => text()();
  TextColumn get valueText => text().nullable()();
  RealColumn get valueNumber => real().nullable()();
  TextColumn get valueJson => text().nullable()();

  /// Chemin relatif au dossier documents (le chemin absolu change sous iOS).
  TextColumn get attachmentLocalPath => text().nullable()();
  BoolColumn get attachmentUploaded =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {responseClientUuid, questionId},
  ];
}

@DataClassName('SyncLogRow')
class LocalSyncLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get direction => text()();
  TextColumn get status => text()();
  IntColumn get recordsCount => integer()();
  TextColumn get details => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Préférences de l'appareil et petits états à conserver après une coupure.
@DataClassName('SettingRow')
class LocalSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
