import 'json_utils.dart';

enum SubjectType {
  household('household', 'Ménage'),
  child('child', 'Enfant'),
  beneficiary('beneficiary', 'Bénéficiaire'),
  facility('facility', 'Structure');

  const SubjectType(this.wire, this.label);
  final String wire;
  final String label;

  static String labelOf(String wire) =>
      values.where((t) => t.wire == wire).firstOrNull?.label ?? wire;
}

/// Entité suivie dans le temps : ménage, enfant, bénéficiaire ou structure.
class SubjectModel {
  const SubjectModel({
    required this.localUuid,
    required this.displayLabel,
    required this.subjectType,
    required this.isSynced,
    this.id,
    this.externalCode,
    this.zoneId,
    this.metadata = const {},
    this.baselineSummary = const {},
    this.syncError,
  });

  /// Identifiant serveur, nul tant que l'entité créée hors ligne n'est pas
  /// synchronisée.
  final int? id;
  final String localUuid;
  final String? externalCode;
  final String displayLabel;
  final String subjectType;
  final int? zoneId;
  final Map<String, dynamic> metadata;
  final Map<String, dynamic> baselineSummary;
  final bool isSynced;

  /// Motif du refus par le serveur, le cas échéant.
  final String? syncError;

  int? get baselineResponseId => asInt(baselineSummary['response_id']);
  DateTime? get baselineCollectedAt =>
      asDateTime(baselineSummary['collected_at']);

  /// Lignes « libellé / valeur » du rappel de la collecte précédente.
  List<(String, String)> get baselineItems {
    final items = baselineSummary['items'];
    if (items is! List) return const [];
    return [
      for (final item in items)
        if (item is Map && item['label'] != null)
          ('${item['label']}', '${item['value'] ?? '—'}'),
    ];
  }
}
