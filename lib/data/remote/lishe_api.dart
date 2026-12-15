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
  }) async {
    try {
      final body = await _send(
        () => _dio.post<Object?>(
          '/auth/login',
          data: {
            'email': email,
            'password': password,
            'device_name': Platform.operatingSystem,
          },
        ),
      );
      return LoginResult.fromJson(body);
    } on SessionExpiredException {
      throw const AuthException('E-mail ou mot de passe incorrect.');
    } on ServerException catch (e) {
      if (e.statusCode == 422 || e.statusCode == 403) {
        throw AuthException(e.message);
      }
      rethrow;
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
    );
    return PullPayload.fromJson(body);
  }

  Future<PushResult> push({
    required List<Map<String, Object?>> subjects,
    required List<Map<String, Object?>> responses,
  }) async {
    final body = await _send(
      () => _dio.post<Object?>(
        '/sync/push',
        data: {'subjects': subjects, 'responses': responses},
      ),
    );
    return PushResult.fromJson(body);
  }

  Future<void> uploadAttachment({
    required String clientUuid,
    required int questionId,
    required String questionCode,
    required File file,
  }) => _send(
    () async => _dio.post<Object?>(
      '/sync/attachments',
      data: FormData.fromMap({
        'client_uuid': clientUuid,
        'question_id': questionId,
        'question_code': questionCode,
        'file': await MultipartFile.fromFile(
          file.path,
          filename: file.uri.pathSegments.last,
          contentType: DioMediaType('image', 'jpeg'),
        ),
      }),
    ),
  );

  Future<Map<String, dynamic>> _send(
    Future<Response<Object?>> Function() request,
  ) async {
    final Response<Object?> response;
    try {
      response = await request();
    } on DioException catch (e) {
      throw _translate(e);
    }
    final body = response.data;
    if (body is Map) {
      // Les API Resources Laravel enveloppent leur contenu dans `data`.
      final data = body['data'];
      return (data is Map ? data : body).cast<String, dynamic>();
    }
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
    final body = response.data;
    final message = body is Map ? asText(body['message']) : null;
    return ServerException(status, message ?? 'Erreur du serveur ($status).');
  }
}
