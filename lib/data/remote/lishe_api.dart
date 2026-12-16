import 'dart:io';

import 'package:dio/dio.dart';

import '../../core/errors/app_exception.dart';
import '../../domain/models/json_utils.dart';
import 'api_models.dart';

/// Client de l'API Laravel `/api/v1`. Contrat détaillé : `docs/API_CONTRACT.md`.
class LisheApi {
  LisheApi({
    required String baseUrl,
    required Future<String?> Function() readToken,
    Dio? dio,
  }) : _dio = dio ?? Dio() {
    _dio.options = BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 60),
      sendTimeout: const Duration(minutes: 3),
      headers: {'Accept': 'application/json'},
    );
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (!options.headers.containsKey('Authorization')) {
            final token = await readToken();
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
      ),
    );
  }

  final Dio _dio;

  Future<LoginResult> login({
    required String email,
    required String password,
    required String deviceId,
  }) async {
    try {
      final body = await _send(
        () => _dio.post<Object?>(
          '/auth/login',
          data: {'email': email, 'password': password, 'device_id': deviceId},
        ),
      );
      return LoginResult.fromJson(body);
    } on ServerException catch (e) {
      throw switch (e.statusCode) {
        422 => const AuthException('E-mail ou mot de passe incorrect.'),
        403 => AuthException(e.message),
        429 => const AuthException(
          'Trop de tentatives. Réessayez dans une minute.',
        ),
        _ => e,
      };
    }
  }

  /// [token] explicite : révoque un jeton qui n'a pas été enregistré.
  Future<void> logout({String? token}) => _send(
    () => _dio.post<Object?>(
      '/auth/logout',
      options: token == null
          ? null
          : Options(headers: {'Authorization': 'Bearer $token'}),
    ),
  );

  Future<PullPayload> pull({String? lastSyncedAt}) async {
    final body = await _send(
      () => _dio.get<Object?>(
        '/sync/pull',
        queryParameters: {'last_synced_at': ?lastSyncedAt},
      ),
      waitsForQuota: true,
    );
    return PullPayload.fromJson(body);
  }

  /// Verdict du serveur pour chaque fiche, par `client_uuid`.
  Future<Map<String, PushItemResult>> push(
    List<Map<String, Object?>> batch,
  ) async {
    final body = await _send(
      () => _dio.post<Object?>('/sync/push', data: {'batch': batch}),
      waitsForQuota: true,
    );
    return {
      for (final item in asMapList(body['results']))
        '${item['client_uuid']}': PushItemResult.fromJson(item),
    };
  }

  Future<void> uploadAttachment({
    required String clientUuid,
    required int questionId,
    required File file,
  }) => _send(
    () async => _dio.post<Object?>(
      '/sync/attachments',
      data: FormData.fromMap({
        'client_uuid': clientUuid,
        'form_question_id': questionId,
        'file': await MultipartFile.fromFile(
          file.path,
          filename: file.uri.pathSegments.last,
          contentType: DioMediaType('image', 'jpeg'),
        ),
      }),
    ),
    waitsForQuota: true,
  );

  /// [waitsForQuota] : le serveur limite le nombre de requêtes par minute, ce
  /// qu'un envoi de nombreuses photos atteint. On patiente alors une fois le
  /// temps demandé au lieu d'échouer.
  Future<Map<String, dynamic>> _send(
    Future<Response<Object?>> Function() request, {
    bool waitsForQuota = false,
  }) async {
    final Response<Object?> response;
    try {
      response = await request();
    } on DioException catch (e) {
      if (waitsForQuota && e.response?.statusCode == 429) {
        final delay = asInt(e.response!.headers.value('retry-after')) ?? 60;
        await Future<void>.delayed(Duration(seconds: delay.clamp(0, 60)));
        return _send(request);
      }
      throw _translate(e);
    }
    final body = response.data;
    if (body is Map) return body.cast<String, dynamic>();
    if (body == null || body == '') return const {};
    // Typiquement la page HTML d'un portail Wi-Fi captif.
    throw const NetworkException(
      'Le réseau répond, mais pas le serveur (portail Wi-Fi ?).',
    );
  }

  static AppException _translate(DioException error) {
    final response = error.response;
    final status = response?.statusCode;
    if (response == null || status == null) return const NetworkException();
    if (status == 401) return const SessionExpiredException();
    if (const {502, 503, 504}.contains(status)) {
      return const NetworkException(
        'Le serveur est momentanément indisponible. Réessayez plus tard.',
      );
    }
    if (status == 429) {
      return ServerException(status, 'Serveur trop sollicité. Réessayez.');
    }
    final body = response.data;
    final message = body is Map ? asText(body['message']) : null;
    return ServerException(status, message ?? 'Erreur du serveur ($status).');
  }
}
