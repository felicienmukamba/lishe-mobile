import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Serveur en mémoire respectant `docs/API_CONTRACT.md`, branché sous Dio.
/// Les tests passent ainsi par le vrai client HTTP.
class FakeServer implements HttpClientAdapter {
  bool online = true;

  /// Le serveur traite la requête, mais la réponse se perd en route.
  bool dropResponses = false;
  bool tokenValid = true;
  int userId = 7;

  Map<String, dynamic> pullBody = {
    'server_time': '2026-12-15T08:00:00.123456Z',
    'zones': <Object>[],
    'surveys': <Object>[],
    'subjects': <Object>[],
  };

  /// `client_uuid` -> erreurs de validation renvoyées pour cette fiche.
  final invalid = <String, Map<String, List<String>>>{};

  /// Fiches dont la présence fait échouer le lot entier avec ce code HTTP.
  final poison = <String, int>{};

  /// `local_uuid` -> identifiant d'une entité que le serveur connaît déjà.
  final knownSubjects = <String, int>{};
  final failingAttachments = <String>{};

  final responses = <String, Map<String, dynamic>>{};
  final subjects = <String, int>{};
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
      if (data['password'] != 'secret') {
        return _json(422, {'message': 'Identifiants incorrects.'});
      }
      return _json(200, {
        'data': {
          'token': 'tok-$userId',
          'user': {
            'id': userId,
            'organization_id': 1,
            'name': 'Agent $userId',
            'email': data['email'],
            'role': 'enumerator',
          },
          'zones': [
            {'id': 1, 'name': 'Goma'},
          ],
        },
      });
    }
    if (!tokenValid || options.headers['Authorization'] == null) {
      return _json(401, {'message': 'Unauthenticated.'});
    }
    switch (options.path) {
      case '/auth/logout':
        logoutCalls++;
        return ResponseBody.fromString('', 204);
      case '/sync/pull':
        return _json(200, {'data': pullBody});
      case '/sync/push':
        return _push(options.data as Map);
      case '/sync/attachments':
        final fields = {
          for (final f in (options.data as FormData).fields) f.key: f.value,
        };
        if (failingAttachments.contains(fields['question_code'])) {
          return _json(413, {'message': 'Fichier trop volumineux.'});
        }
        attachments.add('${fields['client_uuid']}/${fields['question_code']}');
        return _json(201, {'status': 'synced'});
    }
    return _json(404, {'message': 'Route inconnue'});
  }

  ResponseBody _push(Map<dynamic, dynamic> data) {
    // Aller-retour JSON : garantit que la charge utile est sérialisable.
    final body = jsonDecode(jsonEncode(data)) as Map<String, dynamic>;
    final items = (body['responses'] as List).cast<Map<String, dynamic>>();
    for (final item in items) {
      final status = poison[item['client_uuid']];
      if (status != null) return _json(status, {'message': 'Lot refusé'});
    }
    return _json(200, {
      'data': {
        'subjects': [
          for (final s in (body['subjects'] as List).cast<Map>())
            {
              'local_uuid': s['local_uuid'],
              'status': 'synced',
              'id': subjects[s['local_uuid'] as String] ??=
                  knownSubjects[s['local_uuid']] ?? _nextId++,
            },
        ],
        'responses': [for (final item in items) _store(item)],
      },
    });
  }

  Map<String, Object?> _store(Map<String, dynamic> item) {
    final uuid = item['client_uuid'] as String;
    final errors = invalid[uuid];
    if (errors != null) {
      return {
        'client_uuid': uuid,
        'status': 'validation_error',
        'message': 'Données invalides.',
        'errors': errors,
      };
    }
    final isDuplicate = responses.containsKey(uuid);
    responses[uuid] ??= item;
    return {
      'client_uuid': uuid,
      'status': isDuplicate ? 'duplicate' : 'synced',
      'id': _nextId++,
    };
  }

  static ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}
