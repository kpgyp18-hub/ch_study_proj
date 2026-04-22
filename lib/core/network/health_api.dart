import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';

class HealthApi {
  final AppConfig config;

  const HealthApi(this.config);

  Future<String> backendHealth() async {
    final uri = Uri.parse('${config.apiBaseUrl}/health');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Health check failed: ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return '${decoded['service']}:${decoded['status']}';
  }
}
