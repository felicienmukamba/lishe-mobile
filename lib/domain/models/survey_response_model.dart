enum SyncStatus {
  draft('draft', 'Brouillon'),
  readyToSync('ready_to_sync', 'Prêt'),
  syncing('syncing', 'En cours'),
  synced('synced', 'Synchronisé'),
  error('error', 'Erreur');

  const SyncStatus(this.wire, this.label);
  final String wire;
  final String label;

  static SyncStatus parse(String value) =>
      values.firstWhere((s) => s.wire == value);
}

/// Fiche de collecte telle qu'affichée dans les listes et l'en-tête.
class SurveyResponseModel {
  const SurveyResponseModel({
    required this.clientUuid,
    required this.surveyId,
    required this.surveyVersionId,
    required this.surveyTitle,
    required this.status,
    required this.collectedAt,
    required this.updatedAt,
    this.subjectLocalUuid,
    this.subjectLabel,
    this.syncedAt,
    this.errorMessage,
    this.pendingAttachments = 0,
    this.lastSectionIndex = 0,
    this.isCorrection = false,
  });

  final String clientUuid;
  final int surveyId;
  final int surveyVersionId;
  final String surveyTitle;
  final SyncStatus status;
  final DateTime collectedAt;
  final DateTime updatedAt;
  final DateTime? syncedAt;
  final String? subjectLocalUuid;
  final String? subjectLabel;
  final String? errorMessage;

  /// Photos présentes sur l'appareil et pas encore reçues par le serveur.
  final int pendingAttachments;
  final int lastSectionIndex;

  /// Rejetée par un superviseur : le serveur en garde la version d'origine.
  final bool isCorrection;

  bool get isFullySynced =>
      status == SyncStatus.synced && pendingAttachments == 0;
}
