/// Enquête nutritionnelle de démonstration, couvrant tous les types.
Map<String, dynamic> demoSurvey({
  int id = 1,
  int versionId = 10,
  String type = 'followup',
  Map<String, dynamic>? schema,
}) => {
  'id': id,
  'organization_id': 1,
  'title': 'Suivi nutritionnel $id',
  'description': 'Dépistage mensuel des enfants de 6 à 59 mois',
  'domain': 'nutrition',
  'survey_type': type,
  'status': 'active',
  'survey_version_id': versionId,
  'version_number': 1,
  'target_submissions': 50,
  'schema_snapshot_json': schema ?? demoSchema,
};

const demoSchema = <String, dynamic>{
  'sections': [
    {
      'id': 1,
      'code': 'identification',
      'title': 'Identification',
      'questions': [
        {
          'id': 1,
          'code': 'sexe',
          'type': 'single_choice',
          'label': 'Sexe de l\'enfant',
          'is_required': true,
          'options': [
            {'value': 'F', 'label': 'Fille'},
            {'value': 'M', 'label': 'Garçon'},
          ],
        },
        {
          'id': 2,
          'code': 'naissance',
          'type': 'date',
          'label': 'Date de naissance',
          'validation_rules_json': {'max_date': 'today'},
        },
        {
          'id': 3,
          'code': 'malade',
          'type': 'boolean',
          'label': 'L\'enfant a-t-il été malade ces deux dernières semaines ?',
        },
        {
          'id': 4,
          'code': 'symptomes',
          'type': 'multiple_choice',
          'label': 'Symptômes observés',
          'options': [
            {'value': 'fievre', 'label': 'Fièvre'},
            {'value': 'diarrhee', 'label': 'Diarrhée'},
            {'value': 'toux', 'label': 'Toux'},
          ],
          'conditions': [
            {
              'source_question_code': 'malade',
              'operator': 'equals',
              'value': true,
              'action': 'show',
            },
          ],
        },
      ],
    },
    {
      'id': 2,
      'code': 'mesures',
      'title': 'Mesures anthropométriques',
      'questions': [
        {
          'id': 5,
          'code': 'poids',
          'type': 'decimal',
          'label': 'Poids',
          'unit': 'kg',
          'is_required': true,
          'validation_rules_json': {'min': 1, 'max': 40},
        },
        {
          'id': 6,
          'code': 'pb',
          'type': 'number',
          'label': 'Périmètre brachial',
          'hint': 'Bras gauche, à mi-hauteur',
          'unit': 'mm',
          'is_required': true,
          'validation_rules_json': {'min': 60, 'max': 250},
        },
        {
          'id': 7,
          'code': 'statut',
          'type': 'calculated',
          'label': 'Classement selon le périmètre brachial',
          'formula':
              "if({pb} < 115, 'Sévère', if({pb} < 125, 'Modérée', 'Normal'))",
        },
        {
          'id': 8,
          'code': 'photo',
          'type': 'photo',
          'label': 'Photo du carnet de santé',
        },
        {
          'id': 9,
          'code': 'position',
          'type': 'gps',
          'label': 'Position du ménage',
        },
      ],
    },
    {
      'id': 3,
      'code': 'cloture',
      'title': 'Clôture',
      'questions': [
        {
          'id': 10,
          'code': 'satisfaction',
          'type': 'rating_likert',
          'label': 'Coopération du ménage',
        },
        {'id': 11, 'code': 'heure', 'type': 'time', 'label': 'Heure de fin'},
        {
          'id': 12,
          'code': 'langue',
          'type': 'dropdown',
          'label': 'Langue de l\'entretien',
          'options': [
            {'value': 'sw', 'label': 'Swahili'},
            {'value': 'fr', 'label': 'Français'},
          ],
        },
        {
          'id': 13,
          'code': 'notes',
          'type': 'long_text',
          'label': 'Observations',
        },
      ],
    },
  ],
};
