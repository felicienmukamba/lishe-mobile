enum SurveyType {
  baseline('baseline', 'Référence'),
  followup('followup', 'Suivi'),
  routine('routine', 'Routine'),
  adHoc('ad_hoc', 'Ponctuelle');

  const SurveyType(this.wire, this.label);
  final String wire;
  final String label;

  static SurveyType parse(String? value) =>
      values.firstWhere((t) => t.wire == value, orElse: () => adHoc);
}

class SurveyModel {
  const SurveyModel({
    required this.id,
    required this.versionId,
    required this.versionNumber,
    required this.title,
    required this.type,
    this.description,
    this.domain,
    this.targetSubmissions,
    this.subjectType,
    this.collectedCount = 0,
  });

  final int id;
  final int versionId;
  final int versionNumber;
  final String title;
  final String? description;
  final String? domain;
  final SurveyType type;
  final int? targetSubmissions;

  /// Type d'entité suivi par l'enquête, s'il est précisé.
  final String? subjectType;

  /// Fiches finalisées sur cet appareil (hors brouillons).
  final int collectedCount;
}

class ZoneModel {
  const ZoneModel({required this.id, required this.name, this.parentId});

  final int id;
  final int? parentId;
  final String name;
}
