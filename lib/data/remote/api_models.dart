import '../../core/errors/app_exception.dart';
import '../../domain/models/json_utils.dart';

class LoginResult {
  const LoginResult({
    required this.token,
    required this.userId,
    required this.organizationId,
    required this.name,
    required this.email,
    required this.role,
  });

  final String token;
  final int userId;
  final int? organizationId;
  final String name;
  final String email;
  final String role;

  factory LoginResult.fromJson(Map<String, dynamic> json) {
    final token = asText(json['token']);
    final user = asMap(json['user']);
    final userId = asInt(user['id']);
    final email = asText(user['email']);
    if (token == null || userId == null || email == null) {
      throw const ProtocolException('connexion sans jeton ou sans profil');
    }
    return LoginResult(
      token: token,
      userId: userId,
      organizationId: asInt(asMap(user['organization'])['id']),
      name: asText(user['name']) ?? email,
      email: email,
      role: asText(user['role']) ?? 'enumerator',
    );
  }
}

class PullPayload {
  const PullPayload({
    required this.serverTime,
    required this.isDelta,
    required this.zones,
    required this.surveys,
    required this.activeSurveyIds,
    required this.subjects,
    required this.responseStatuses,
  });

  final String? serverTime;

  /// Faux : [subjects] est la liste complète, et non les seuls changements.
  final bool isDelta;

  /// Toujours la liste complète.
  final List<Map<String, dynamic>> zones;
  final List<Map<String, dynamic>> surveys;

  /// Toutes les enquêtes encore affectées, modifiées ou non.
  final Set<int> activeSurveyIds;
  final List<Map<String, dynamic>> subjects;
  final List<Map<String, dynamic>> responseStatuses;

  factory PullPayload.fromJson(Map<String, dynamic> json) {
    // Sans ce contrôle, une réponse tronquée passerait pour « plus rien n'est
    // affecté à l'enquêteur » et viderait l'appareil.
    for (final key in const [
      'intervention_zones',
      'surveys',
      'active_survey_ids',
      'subjects',
    ]) {
      if (json[key] is! List) throw ProtocolException('liste « $key » absente');
    }
    return PullPayload(
      serverTime: asText(json['server_time']),
      isDelta: asBool(json['is_delta']),
      zones: asMapList(json['intervention_zones']),
      surveys: asMapList(json['surveys']),
      activeSurveyIds: {
        for (final id in json['active_survey_ids'] as List) ?asInt(id),
      },
      subjects: asMapList(json['subjects']),
      responseStatuses: asMapList(json['response_statuses']),
    );
  }
}

/// Verdict du serveur pour une fiche du lot.
class PushItemResult {
  const PushItemResult({required this.status, this.message});

  final String status;
  final String? message;

  /// `duplicate` : la fiche avait déjà été reçue, seule la réponse s'était
  /// perdue.
  bool get isAccepted => status == 'synced' || status == 'duplicate';

  /// Panne passagère : la même fiche peut être renvoyée telle quelle.
  bool get isTemporary => status == 'server_error';

  factory PushItemResult.fromJson(Map<String, dynamic> json) {
    // Les messages du serveur nomment déjà la question concernée.
    final messages = [
      for (final value in asMap(json['errors']).values)
        if (value is List) ...value.map((m) => '$m') else '$value',
    ];
    return PushItemResult(
      status: asText(json['status']) ?? '',
      message: messages.isEmpty ? null : messages.join('\n'),
    );
  }
}
