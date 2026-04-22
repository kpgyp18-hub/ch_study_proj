import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'core/config/app_config.dart';

Future<void> bootstrap(AppEnvironment environment) async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = await AppConfig.load(environment);
  runApp(ChStudyApp(config: config));
}
