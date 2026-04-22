import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';

class AuthResult {
  final String userId;
  final String accessToken;

  const AuthResult({required this.userId, required this.accessToken});
}

class StudyApi {
  final AppConfig config;

  const StudyApi(this.config);

  Future<AuthResult> signup({required String email, required String password}) async {
    final uri = Uri.parse('${config.apiBaseUrl}/api/v1/auth/signup');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode != 200) {
      throw Exception('Signup failed: ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return AuthResult(
      userId: decoded['user_id'] as String,
      accessToken: decoded['access_token'] as String,
    );
  }

  Future<AuthResult> login({required String email, required String password}) async {
    final uri = Uri.parse('${config.apiBaseUrl}/api/v1/auth/login');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode != 200) {
      throw Exception('Login failed: ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return AuthResult(
      userId: decoded['user_id'] as String,
      accessToken: decoded['access_token'] as String,
    );
  }

  Future<void> upsertProgress({
    required String token,
    required String lessonId,
    required int score,
  }) async {
    final uri = Uri.parse('${config.apiBaseUrl}/api/v1/progress');
    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'lesson_id': lessonId, 'score': score}),
    );

    if (response.statusCode != 200) {
      throw Exception('Upsert progress failed: ${response.statusCode}');
    }
  }

  Future<String> getMyProgress({required String token}) async {
    final uri = Uri.parse('${config.apiBaseUrl}/api/v1/progress/me');
    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      throw Exception('Get progress failed: ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final items = decoded['items'] as List<dynamic>;
    if (items.isEmpty) {
      return 'no progress';
    }

    final first = items.first as Map<String, dynamic>;
    return '${first['lesson_id']}:${first['score']}';
  }
}
