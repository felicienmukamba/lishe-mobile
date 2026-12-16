import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Serveur en mémoire au format de l'API Laravel, branché sous Dio : les tests
/// passent ainsi par le vrai client HTTP. `test/e2e/real_api_test.dart` vérifie,
/// contre le vrai backoffice, que ce format est le bon.
class FakeServer implements HttpClientAdapter {
  bool online = true;

  /// Le serveur traite la requête, mais la réponse se perd en route.
  bool dropResponses = false;
  bool tokenValid = true;
  int userId = 7;

  Map<String, dynamic> pullBody = {
    'server_time': '2026-12-15T08:00:00Z',
    'is_delta': false,
    'surveys': <Object>[],
    'active_survey_ids': <Object>[],
    'intervention_zones': <Object>[],
    'subjects': <Object>[],
    'response_statuses': <Object>[],
  };

  /// `client_uuid` -> erreurs de validation renvoyées pour cette fiche.
  final invalid = <String, Map<String, List<String>>>{};

  /// Fiches dont la présence fait échouer le lot entier avec ce code HTTP.
  final poison = <String, int>{};

  /// Fiches que le serveur n'arrive momentanément pas à enregistrer.
  final temporaryFailures = <String>{};

  /// Identifiants des questions dont la photo est refusée.
  final failingAttachments = <String>{};

  /// Nombre de requêtes à refuser pour dépassement de quota.
  int throttled = 0;

  final responses = <String, Map<String, dynamic>>{};
  final attachments = <String>[];
  final requests = <RequestOptions>[];
  int logoutCalls = 0;
  int _nextId = 1000;

  List<RequestOptions> callsTo(String path) =>
      requests.where((r) => r.path == path).toList();

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (!online) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'hors ligne',
      );
    }
    requests.add(options);
    await requestStream?.drain<void>();
    final response = _route(options);
    if (dropResponses) throw const SocketException('connexion coupée');
    return response;
  }

  ResponseBody _route(RequestOptions options) {
    if (options.path == '/auth/login') {
      final data = options.data as Map;
      if (data['device_id'] == null || data['password'] != 'secret') {
        return _json(422, {
          'message': 'These credentials do not match our records.',
        });
      }
      return _json(200, {
        'token': 'tok-$userId',
        'token_type': 'Bearer',
        'user': {
          'id': userId,
          'name': 'Agent $userId',
          'email': data['email'],
          'phone': null,
          'role': 'enumerator',
          'organization': {'id': 1, 'name': 'ONG', 'code': 'ONG'},
          'intervention_zone_ids': [1],
        },
      });
    }
    if (!tokenValid || options.headers['Authorization'] == null) {
      return _json(401, {'message': 'Unauthenticated.'});
    }
    if (throttled > 0) {
      throttled--;
      return _json(429, {'message': 'Too Many Attempts.'}, retryAfter: 0);
    }
    switch (options.path) {
      case '/auth/logout':
        logoutCalls++;
        return _json(200, {'message': 'Déconnexion effectuée.'});
      case '/sync/pull':
        return _json(200, pullBody);
      case '/sync/push':
        return _push(options.data as Map);
      case '/sync/attachments':
        final fields = {
          for (final f in (options.data as FormData).fields) f.key: f.value,
        };
        final question = fields['form_question_id'];
        if (failingAttachments.contains(question)) {
          return _json(422, {'message': 'Fichier trop volumineux.'});
        }
        attachments.add('${fields['client_uuid']}/$question');
        return _json(201, {'status': 'synced'});
    }
    return _json(404, {'message': 'Route inconnue'});
  }

  ResponseBody _push(Map<dynamic, dynamic> data) {
    // Aller-retour JSON : garantit que la charge utile est sérialisable.
    final body = jsonDecode(jsonEncode(data)) as Map<String, dynamic>;
    final items = (body['batch'] as List).cast<Map<String, dynamic>>();
    for (final item in items) {
      final status = poison[item['client_uuid']];
      if (status != null) return _json(status, {'message': 'Lot refusé'});
    }
    return _json(200, {
      'results': [for (final item in items) _store(item)],
      'summary': {'received': items.length},
    });
  }

  Map<String, Object?> _store(Map<String, dynamic> item) {
    final uuid = item['client_uuid'] as String;
    Map<String, Object?> result(String status, [Object errors = const []]) => {
      'client_uuid': uuid,
      'status': status,
      'response_id': status == 'synced' ? _nextId++ : null,
      'review_status': 'pending_review',
      'pending_attachments': <int>[],
      // PHP sérialise un tableau vide en liste.
      'errors': errors,
    };
    if (temporaryFailures.contains(uuid)) {
      return result('server_error', {
        'server': ['Erreur temporaire du serveur.'],
      });
    }
    if (invalid[uuid] case final errors?) {
      return result('validation_error', errors);
    }
    if (responses.containsKey(uuid) && item['is_correction'] != true) {
      return result('duplicate');
    }
    responses[uuid] = item;
    return result('synced');
  }

  static ResponseBody _json(int status, Object body, {int? retryAfter}) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
          if (retryAfter != null) 'retry-after': ['$retryAfter'],
        },
      );
}
