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
    required this.zones,
  });

  final String token;
  final int userId;
  final int? organizationId;
  final String name;
  final String email;
  final String role;
  final List<Map<String, dynamic>> zones;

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
      organizationId: asInt(user['organization_id']),
      name: asText(user['name']) ?? email,
      email: email,
      role: asText(user['role']) ?? 'enumerator',
      zones: asMapList(json['zones']),
    );
  }
}

class PullPayload {
  const PullPayload({
    required this.serverTime,
    required this.zones,
    required this.surveys,
    required this.subjects,
    required this.deletedZoneIds,
    required this.deletedSurveyIds,
    required this.deletedSubjectIds,
  });

  final String? serverTime;
  final List<Map<String, dynamic>> zones;
  final List<Map<String, dynamic>> surveys;
  final List<Map<String, dynamic>> subjects;
  final Set<int> deletedZoneIds;
  final Set<int> deletedSurveyIds;
  final Set<int> deletedSubjectIds;

  factory PullPayload.fromJson(Map<String, dynamic> json) {
    // Sans ce contrôle, une réponse tronquée passerait pour « plus rien n'est
    // affecté à l'enquêteur » et viderait l'appareil.
    for (final key in const ['zones', 'surveys', 'subjects']) {
      if (json[key] is! List) throw ProtocolException('liste « $key » absente');
    }
    final deleted = asMap(json['deleted']);
    Set<int> ids(String key) => {
      for (final id in deleted[key] as List? ?? const []) ?asInt(id),
    };
    return PullPayload(
      serverTime: asText(json['server_time']),
      zones: asMapList(json['zones']),
      surveys: asMapList(json['surveys']),
      subjects: asMapList(json['subjects']),
      deletedZoneIds: ids('zone_ids'),
      deletedSurveyIds: ids('survey_ids'),
      deletedSubjectIds: ids('subject_ids'),
    );
  }
}

/// Verdict du serveur pour un élément du lot.
class PushItemResult {
  const PushItemResult({required this.status, this.serverId, this.message});

  final String status;
  final int? serverId;
  final String? message;

  /// `duplicate` : le lot avait déjà été reçu, seule la réponse s'était perdue.
  bool get isAccepted => status == 'synced' || status == 'duplicate';

  factory PushItemResult.fromJson(Map<String, dynamic> json) {
    final errors = json['errors'];
    final details = [
      ?asText(json['message']),
      if (errors is Map)
        for (final MapEntry(:key, :value) in errors.entries)
          '• $key : ${value is List ? value.join(' ') : value}',
    ];
    return PushItemResult(
      status: asText(json['status']) ?? '',
      serverId: asInt(json['id']),
      message: details.isEmpty ? null : details.join('\n'),
    );
  }
}

class PushResult {
  const PushResult({required this.subjects, required this.responses});

  /// Par `local_uuid`.
  final Map<String, PushItemResult> subjects;

  /// Par `client_uuid`.
  final Map<String, PushItemResult> responses;

  factory PushResult.fromJson(Map<String, dynamic> json) {
    Map<String, PushItemResult> index(String list, String key) => {
      for (final item in asMapList(json[list]))
        '${item[key]}': PushItemResult.fromJson(item),
    };
    return PushResult(
      subjects: index('subjects', 'local_uuid'),
      responses: index('responses', 'client_uuid'),
    );
  }
}
