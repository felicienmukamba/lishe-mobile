enum SubjectType {
  household('household', 'Ménage'),
  child('child', 'Enfant'),
  pregnantWoman('pregnant_woman', 'Femme enceinte'),
  healthFacility('health_facility', 'Structure de santé');

  const SubjectType(this.wire, this.label);
  final String wire;
  final String label;

  static String labelOf(String wire) =>
      values.where((t) => t.wire == wire).firstOrNull?.label ?? wire;
}

/// Rappel de la collecte précédente d'une entité.
class PreviousCollection {
  const PreviousCollection({required this.collectedAt, this.items = const []});

  final DateTime collectedAt;

  /// Lignes « libellé / valeur ». Vide si la fiche vient d'un autre appareil et
  /// que le serveur n'en a transmis que la date.
  final List<(String, String)> items;
}

/// Collecte connue du serveur, avec ses valeurs s'il les a transmises.
typedef SubjectVisit = ({
  String clientUuid,
  DateTime collectedAt,
  List<(String, String)> items,
});

/// Entité suivie dans le temps : ménage, enfant, femme enceinte ou structure.
class SubjectModel {
  const SubjectModel({
    required this.localUuid,
    required this.externalCode,
    required this.displayLabel,
    required this.subjectType,
    required this.isSynced,
    this.zoneId,
    this.history = const [],
  });

  final String localUuid;
  final String externalCode;
  final String displayLabel;
  final String subjectType;
  final int? zoneId;

  /// Collectes connues du serveur.
  final List<SubjectVisit> history;
  final bool isSynced;
}
