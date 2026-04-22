import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/study_api.dart';
import '../../../../core/state/user_session.dart';

class ProgressPage extends StatefulWidget {
  final AppConfig config;
  final UserSession session;

  const ProgressPage({super.key, required this.config, required this.session});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  late final StudyApi _studyApi;

  final _lessonIdController = TextEditingController(text: 'hsk1-lesson-01');
  final _scoreController = TextEditingController(text: '85');

  String _result = '-';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _studyApi = StudyApi(widget.config);
  }

  @override
  void dispose() {
    _lessonIdController.dispose();
    _scoreController.dispose();
    super.dispose();
  }

  Future<void> _saveAndFetch() async {
    if (widget.session.accessToken == null) {
      setState(() {
        _result = 'not authenticated';
      });
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      final score = int.tryParse(_scoreController.text.trim()) ?? 0;
      await _studyApi.upsertProgress(
        token: widget.session.accessToken!,
        lessonId: _lessonIdController.text.trim(),
        score: score,
      );

      final result = await _studyApi.getMyProgress(token: widget.session.accessToken!);
      setState(() {
        _result = result;
      });
    } catch (_) {
      setState(() {
        _result = 'progress failed';
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('학습진도')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('인증 사용자: ${widget.session.userId ?? '-'}'),
            const SizedBox(height: 10),
            TextField(
              controller: _lessonIdController,
              decoration: const InputDecoration(labelText: 'Lesson ID'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _scoreController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Score (0-100)'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loading ? null : _saveAndFetch,
              child: Text(_loading ? '처리 중...' : '진도 저장/조회 실행'),
            ),
            const SizedBox(height: 12),
            Text('결과: $_result'),
          ],
        ),
      ),
    );
  }
}
