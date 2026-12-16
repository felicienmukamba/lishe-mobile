/// Enquête telle que la renvoie `GET /sync/pull`.
Map<String, dynamic> demoSurvey({
  int id = 1,
  int versionId = 10,
  String type = 'followup',
  Map<String, dynamic>? schema,
}) => {
  'id': id,
  'title': 'Suivi nutritionnel $id',
  'description': 'Dépistage mensuel des enfants de 6 à 59 mois',
  'domain': 'nutrition',
  'survey_type': type,
  'parent_survey_id': null,
  'starts_at': '2026-12-01T00:00:00Z',
  'ends_at': null,
  'version': {
    'id': versionId,
    'version_number': 1,
    'published_at': '2026-12-01T08:00:00Z',
    'schema': schema ?? demoSchema,
  },
  'assignments': [
    {'id': 1, 'intervention_zone_id': 1, 'target_submissions': 30},
    {'id': 2, 'intervention_zone_id': 3, 'target_submissions': 20},
  ],
};

/// Question au format de `survey_versions.schema_snapshot_json`.
Map<String, dynamic> question(
  int id,
  String code,
  String type, {
  String? label,
  bool required = false,
  Map<String, Object?>? rules,
  List<(String, String, num?)> options = const [],
  List<Map<String, Object?>> conditions = const [],
  String? formula,
}) => {
  'id': id,
  'code': code,
  'label': label ?? code,
  'help_text': null,
  'question_type': type,
  'is_required': required,
  'sort_order': id,
  'validation_rules': rules,
  'calculation_formula': formula,
  'options': [
    for (final (value, label, weight) in options)
      {'value': value, 'label': label, 'score_weight': weight, 'sort_order': 0},
  ],
  'conditions': conditions,
};

Map<String, Object?> condition(
  int sourceId,
  String operator,
  String? value,
  String action, [
  int group = 0,
]) => {
  'source_question_id': sourceId,
  'operator': operator,
  'comparison_value': value,
  'action': action,
  'logic_group': group,
};

Map<String, dynamic> section(
  String title,
  List<Map<String, dynamic>> questions, {
  Map<String, Object?>? visibility,
}) => {
  'id': 1,
  'title': title,
  'description': null,
  'sort_order': 0,
  'visibility_rule': visibility,
  'questions': questions,
};

final demoSchema = <String, dynamic>{
  'schema_format': 1,
  'survey': {
    'id': 1,
    'settings': {'subject_type': 'child'},
  },
  'sections': [
    section('Identification', [
      question(
        1,
        'sexe',
        'single_choice',
        label: 'Sexe de l\'enfant',
        required: true,
        options: [('F', 'Fille', null), ('M', 'Garçon', null)],
      ),
      question(
        2,
        'naissance',
        'date',
        label: 'Date de naissance',
        rules: {'max_date': 'today'},
      ),
      question(
        3,
        'malade',
        'boolean',
        label: 'L\'enfant a-t-il été malade ces deux dernières semaines ?',
      ),
      question(
        4,
        'symptomes',
        'multiple_choice',
        label: 'Symptômes observés',
        options: [
          ('fievre', 'Fièvre', null),
          ('diarrhee', 'Diarrhée', null),
          ('toux', 'Toux', null),
        ],
        conditions: [condition(3, 'equals', 'true', 'show')],
      ),
    ]),
    section('Mesures anthropométriques', [
      question(
        5,
        'poids',
        'decimal',
        label: 'Poids',
        required: true,
        rules: {'min': 1, 'max': 40, 'unit': 'kg'},
      ),
      question(
        6,
        'pb',
        'number',
        label: 'Périmètre brachial',
        required: true,
        rules: {
          'min': 60,
          'max': 250,
          'unit': 'mm',
          'alerts': [
            {
              'operator': 'lt',
              'value': 115,
              'level': 'critical',
              'label': 'Malnutrition sévère',
            },
            {
              'operator': 'lt',
              'value': 125,
              'level': 'warning',
              'label': 'Malnutrition modérée',
            },
          ],
        },
      ),
      question(
        7,
        'pb_cm',
        'calculated',
        label: 'Périmètre brachial en centimètres',
        rules: {'unit': 'cm'},
        formula: 'round({pb} / 10, 1)',
      ),
      question(8, 'photo', 'photo', label: 'Photo du carnet de santé'),
      question(9, 'position', 'gps', label: 'Position du ménage'),
    ]),
    section('Clôture', [
      question(
        10,
        'satisfaction',
        'rating_likert',
        label: 'Coopération du ménage',
        rules: {'scale_min_label': 'Faible', 'scale_max_label': 'Excellente'},
      ),
      question(11, 'heure', 'time', label: 'Heure de fin'),
      question(
        12,
        'langue',
        'dropdown',
        label: 'Langue de l\'entretien',
        options: [('sw', 'Swahili', null), ('fr', 'Français', null)],
      ),
      question(13, 'notes', 'long_text', label: 'Observations'),
    ]),
  ],
};
