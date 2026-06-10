import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/models.dart';

class ApiClient {
  static const String _baseUrl = 'http://localhost:5000/api';
  // For physical device: replace with your machine's IP
  // For production: replace with your VPS URL

  late final Dio _dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  ApiClient() {
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 60),
      headers: {'Content-Type': 'application/json'},
    ));

    // Auth interceptor — attach JWT automatically
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: 'jwt_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) {
        // 401 → clear token, let app handle re-login
        if (error.response?.statusCode == 401) {
          _storage.delete(key: 'jwt_token');
        }
        handler.next(error);
      },
    ));
  }

  // ─── Auth ──────────────────────────────────────────────────────────────────

  Future<AuthResponse> register(String email, String password, String name) async {
    final res = await _dio.post('/auth/register', data: {
      'email': email,
      'password': password,
      'displayName': name,
    });
    final auth = AuthResponse.fromJson(res.data);
    await _storage.write(key: 'jwt_token', value: auth.token);
    await _storage.write(key: 'user_id', value: auth.userId);
    return auth;
  }

  Future<AuthResponse> login(String email, String password) async {
    final res = await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    final auth = AuthResponse.fromJson(res.data);
    await _storage.write(key: 'jwt_token', value: auth.token);
    await _storage.write(key: 'user_id', value: auth.userId);
    return auth;
  }

  Future<String?> getSavedUserId() => _storage.read(key: 'user_id');
  Future<String?> getSavedToken() => _storage.read(key: 'jwt_token');

  Future<void> logout() async {
    await _storage.delete(key: 'jwt_token');
    await _storage.delete(key: 'user_id');
  }

  // ─── Sessions ──────────────────────────────────────────────────────────────

  Future<StartSessionResponse> startSession({
    required String userId,
    required String bodyZone,
    required List<String> sensations,
    required String bodyDescription,
    required String context,
  }) async {
    final res = await _dio.post('/sessions/start', data: {
      'userId': userId,
      'bodyZone': bodyZone,
      'sensations': sensations,
      'bodyDescription': bodyDescription,
      'context': context,
    });
    return StartSessionResponse.fromJson(res.data);
  }

  Future<SendMessageResponse> sendMessage(String sessionId, String text) async {
    final res = await _dio.post('/sessions/$sessionId/message', data: {'text': text});
    return SendMessageResponse.fromJson(res.data);
  }

  Future<FinishSessionResponse> finishSession(String sessionId) async {
    final res = await _dio.post('/sessions/$sessionId/finish');
    return FinishSessionResponse.fromJson(res.data);
  }

  Future<FinishSessionResponse?> getSessionResult(String sessionId) async {
    try {
      final res = await _dio.get('/sessions/$sessionId/result');
      return FinishSessionResponse.fromJson(res.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<List<SessionListItem>> getDiary() async {
    final res = await _dio.get('/sessions/diary');
    return (res.data as List).map((e) => SessionListItem.fromJson(e)).toList();
  }
}
