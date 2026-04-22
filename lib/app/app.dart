import 'package:flutter/material.dart';

import '../core/config/app_config.dart';
import '../core/state/user_session.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/signup_page.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/progress/presentation/pages/progress_page.dart';
import '../features/pronunciation/presentation/pages/pronunciation_page.dart';
import '../features/vocabulary/data/vocabulary_repository.dart';
import '../features/vocabulary/presentation/pages/vocabulary_list_page.dart';

class ChStudyApp extends StatefulWidget {
  final AppConfig config;

  const ChStudyApp({super.key, required this.config});

  @override
  State<ChStudyApp> createState() => _ChStudyAppState();
}

class _ChStudyAppState extends State<ChStudyApp> {
  late final UserSession _session;
  late final Future<void> _initFuture;

  @override
  void initState() {
    super.initState();
    _session = UserSession();
    _initFuture = _session.init();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: widget.config.appName,
      theme: AppTheme.light(),
      debugShowCheckedModeBanner: false,
      home: FutureBuilder<void>(
        future: _initFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          return HomePage(config: widget.config, session: _session);
        },
      ),
      routes: {
        '/signup': (_) => SignupPage(config: widget.config, session: _session),
        '/login': (_) => LoginPage(config: widget.config, session: _session),
        '/progress': (_) => ProgressPage(config: widget.config, session: _session),
        '/vocabulary': (_) => VocabularyListPage(config: widget.config),
        '/pronunciation': (_) => FutureBuilder(
              future: VocabularyRepository().loadHsk1(),
              builder: (ctx, snap) {
                if (!snap.hasData) {
                  return const Scaffold(body: Center(child: CircularProgressIndicator()));
                }
                return PronunciationPage(config: widget.config, words: snap.data!);
              },
            ),
      },
    );
  }
}
