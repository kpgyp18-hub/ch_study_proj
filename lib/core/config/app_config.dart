import 'package:flutter_dotenv/flutter_dotenv.dart';

enum AppEnvironment { dev, staging, prod }

class AppConfig {
  final AppEnvironment environment;
  final String appName;
  final String apiBaseUrl;
  final String mlBaseUrl;

  const AppConfig({
    required this.environment,
    required this.appName,
    required this.apiBaseUrl,
    required this.mlBaseUrl,
  });

  static Future<AppConfig> load(AppEnvironment environment) async {
    final fileName = switch (environment) {
      AppEnvironment.dev => '.env.dev',
      AppEnvironment.staging => '.env.staging',
      AppEnvironment.prod => '.env.prod',
    };

    await dotenv.load(fileName: fileName);

    return AppConfig(
      environment: environment,
      appName: dotenv.env['APP_NAME'] ?? 'Chinese Study',
      apiBaseUrl: dotenv.env['API_BASE_URL'] ?? '',
      mlBaseUrl: dotenv.env['ML_BASE_URL'] ?? 'http://127.0.0.1:8100',
    );
  }
}
