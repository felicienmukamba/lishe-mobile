// Serveur de développement conforme à docs/API_CONTRACT.md, en attendant l'API
// Laravel. Données en mémoire, aucune vraie authentification : ne jamais
// l'exposer hors de la machine de développement.
//
//   dart run tool/mock_server.dart [port]
//
// N'importe quel e-mail, mot de passe « secret ».
import 'dart:convert';
import 'dart:io';

import '../test/support/demo_survey.dart';

final _responses = <String, int>{};
final _subjects = <String, int>{};
var _nextId = 1000;

Future<void> main(List<String> args) async {
  final port = args.isEmpty ? 8000 : int.parse(args.first);
  // L'émulateur Android atteint cette adresse par 10.0.2.2.
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  stdout.writeln('Serveur de test : http://localhost:$port/api/v1');
  await for (final request in server) {
    try {
      final (status, body) = await _handle(request);
      stdout.writeln('${request.method} ${request.uri} -> $status');
      request.response.statusCode = status;
      if (body != null) {
        request.response.headers.contentType = ContentType.json;
        request.response.write(jsonEncode(body));
      }
    } on Object catch (e) {
      stdout.writeln('${request.method} ${request.uri} -> 500 : $e');
      request.response.statusCode = 500;
    }
    await request.response.close();
  }
}

Future<(int, Object?)> _handle(HttpRequest request) async {
  final path = request.uri.path.replaceFirst('/api/v1', '');
  if (path == '/auth/login') {
    final data = await _json(request);
    if (data['password'] != 'secret') {
      return (422, {'message': 'Identifiants incorrects.'});
    }
    return (
      200,
      {
        'token': 'jeton-de-test',
        'user': {
          'id': 1,
          'organization_id': 1,
          'name': 'Agent de test',
          'email': data['email'],
          'role': 'enumerator',
        },
        'zones': _zones,
      },
    );
  }
  if (request.headers.value('authorization') != 'Bearer jeton-de-test') {
    return (401, {'message': 'Unauthenticated.'});
  }
  switch (path) {
    case '/auth/logout':
      return (204, null);
    case '/sync/pull':
      return (
        200,
        {
          'server_time': DateTime.now().toUtc().toIso8601String(),
          'zones': _zones,
          'surveys': [
            demoSurvey(),
            {
              ...demoSurvey(id: 2, versionId: 20, type: 'ad_hoc'),
              'title': 'Visite de structure',
              'description': 'Fiche ponctuelle, sans entité suivie',
            },
          ],
          'subjects': [
            {
              'id': 5,
              'external_code': 'ENF-005',
              'display_label': 'Enfant Test A',
              'subject_type': 'child',
              'intervention_zone_id': 2,
              'last_baseline_summary_json': {
                'response_id': 88,
                'collected_at': '2026-11-01T09:00:00Z',
                'items': [
                  {'label': 'Poids', 'value': '8,4 kg'},
                  {'label': 'Périmètre brachial', 'value': '118 mm'},
                ],
              },
            },
          ],
        },
      );
    case '/sync/push':
      final data = await _json(request);
      stdout.writeln(const JsonEncoder.withIndent('  ').convert(data));
      return (
        200,
        {
          'subjects': _accept(
            data['subjects'] as List,
            'local_uuid',
            _subjects,
          ),
          'responses': _accept(
            data['responses'] as List,
            'client_uuid',
            _responses,
          ),
        },
      );
    case '/sync/attachments':
      final size = await request.fold(0, (sum, chunk) => sum + chunk.length);
      stdout.writeln('Photo reçue : ${size ~/ 1024} Ko');
      return (201, {'status': 'synced'});
  }
  return (404, {'message': 'Route inconnue'});
}

const _zones = [
  {'id': 1, 'name': 'Goma'},
  {'id': 2, 'parent_id': 1, 'name': 'Himbi'},
];

Future<Map<String, dynamic>> _json(HttpRequest request) async =>
    jsonDecode(await utf8.decodeStream(request)) as Map<String, dynamic>;

List<Object> _accept(List<dynamic> items, String key, Map<String, int> known) =>
    [
      for (final item in items.cast<Map<String, dynamic>>())
        {
          key: item[key],
          'status': known.containsKey(item[key]) ? 'duplicate' : 'synced',
          'id': known[item[key] as String] ??= _nextId++,
        },
    ];
