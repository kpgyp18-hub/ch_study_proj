import 'package:flutter_test/flutter_test.dart';

import 'package:ch_study_proj/app/app.dart';
import 'package:ch_study_proj/core/config/app_config.dart';

void main() {
  testWidgets('shows dashboard and navigation buttons', (tester) async {
    const config = AppConfig(
      environment: AppEnvironment.dev,
      appName: 'Chinese Study DEV',
      apiBaseUrl: 'http://127.0.0.1:8000',
    );

    await tester.pumpWidget(const ChStudyApp(config: config));
    await tester.pumpAndSettle();

    expect(find.text('중국어 학습'), findsOneWidget);
    expect(find.text('학습 앱 초기 구조 준비 완료'), findsOneWidget);
    expect(find.textContaining('환경: dev'), findsOneWidget);
    expect(find.textContaining('Backend health:'), findsOneWidget);
    expect(find.textContaining('인증 상태:'), findsOneWidget);
    expect(find.text('회원가입 화면으로 이동'), findsOneWidget);
    expect(find.text('로그인 화면으로 이동'), findsOneWidget);
    expect(find.text('학습진도 화면으로 이동'), findsOneWidget);
  });
}
