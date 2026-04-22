import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/pronunciation_api.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../vocabulary/domain/models/word.dart';

class PronunciationPage extends StatefulWidget {
  final AppConfig config;
  final List<Word> words;
  final int initialIndex;

  const PronunciationPage({
    super.key,
    required this.config,
    required this.words,
    this.initialIndex = 0,
  });

  @override
  State<PronunciationPage> createState() => _PronunciationPageState();
}

class _PronunciationPageState extends State<PronunciationPage>
    with SingleTickerProviderStateMixin {
  late final PronunciationApi _api;
  final _recorder = AudioRecorder();
  final _stt = SpeechToText();

  int _index = 0;
  bool _sttReady = false;
  bool _recording = false;
  bool _analyzing = false;
  String _recognizedText = '';
  PronunciationResult? _result;

  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _api = PronunciationApi(widget.config);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _initStt();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _recorder.dispose();
    _stt.cancel();
    super.dispose();
  }

  Word get _word => widget.words[_index];

  Future<void> _initStt() async {
    final available = await _stt.initialize();
    if (mounted) setState(() => _sttReady = available);
  }

  Future<void> _startRecording() async {
    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) {
      _showSnack('마이크 권한이 필요합니다.');
      return;
    }

    setState(() {
      _recording = true;
      _recognizedText = '';
      _result = null;
    });

    if (_sttReady) {
      await _stt.listen(
        onResult: (r) {
          if (mounted) setState(() => _recognizedText = r.recognizedWords);
        },
        localeId: 'zh_CN',
        listenMode: ListenMode.dictation,
      );
    }

    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.opus, sampleRate: 16000),
      path: '',
    );
  }

  Future<void> _stopAndAnalyze() async {
    if (!_recording) return;
    setState(() => _recording = false);

    await _stt.stop();
    final path = await _recorder.stop();

    if (path == null) {
      _showSnack('녹음 파일을 찾을 수 없습니다.');
      return;
    }

    // Web 환경에서는 record 패키지가 blob URL을 반환하므로 bytes 직접 접근 불가.
    // STT 인식 결과(recognized_text)로만 텍스트 채점하고 음향 점수는 0으로 처리.
    final audioBytes = Uint8List(0);
    if (audioBytes.isEmpty) {
      _showSnack('녹음 데이터를 읽지 못했습니다. STT 결과로만 채점합니다.');
    }

    setState(() => _analyzing = true);
    try {
      final result = await _api.analyze(
        audioBytes: audioBytes,
        audioMimeType: 'audio/webm',
        hanzi: _word.hanzi,
        recognizedText: _recognizedText,
      );
      setState(() => _result = result);
    } catch (e) {
      _showSnack('분석 서버 연결 실패: ML 서버가 실행 중인지 확인하세요.');
    } finally {
      setState(() => _analyzing = false);
    }
  }

  void _resetWord(int newIndex) {
    setState(() {
      _index = newIndex;
      _recognizedText = '';
      _result = null;
    });
  }

  void _nextWord() {
    if (_index < widget.words.length - 1) _resetWord(_index + 1);
  }

  void _prevWord() {
    if (_index > 0) _resetWord(_index - 1);
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text('발음 연습 ${_index + 1} / ${widget.words.length}'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: LinearProgressIndicator(
            value: (_index + 1) / widget.words.length,
            backgroundColor: Colors.white24,
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            minHeight: 3,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 8),
            _buildWordCard(),
            const SizedBox(height: 28),
            _buildRecordButton(),
            const SizedBox(height: 16),
            _buildSttResult(),
            if (_analyzing) ...[
              const SizedBox(height: 24),
              const CircularProgressIndicator(),
              const SizedBox(height: 8),
              const Text('발음 분석 중...', style: TextStyle(color: AppColors.textSecondary)),
            ],
            if (_result != null) ...[
              const SizedBox(height: 24),
              _buildResult(),
            ],
            const SizedBox(height: 32),
            _buildNavigation(),
          ],
        ),
      ),
    );
  }

  Widget _buildWordCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryDark, AppColors.primary],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(60),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            _word.hanzi,
            style: const TextStyle(
              fontSize: 64,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(30),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _word.pinyin,
              style: const TextStyle(fontSize: 22, color: Colors.white, letterSpacing: 1),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _word.meaning,
            style: const TextStyle(fontSize: 16, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordButton() {
    return Column(
      children: [
        GestureDetector(
          onTapDown: (_) => _startRecording(),
          onTapUp: (_) => _stopAndAnalyze(),
          onTapCancel: () => _stopAndAnalyze(),
          child: AnimatedBuilder(
            animation: _pulseAnim,
            builder: (context, child) {
              final scale = _recording ? _pulseAnim.value : 1.0;
              return Transform.scale(
                scale: scale,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _recording ? AppColors.wrong : AppColors.primary,
                    boxShadow: [
                      BoxShadow(
                        color: (_recording ? AppColors.wrong : AppColors.primary)
                            .withAlpha(80),
                        blurRadius: 20,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: Icon(
                    _recording ? Icons.stop : Icons.mic,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _recording ? '손 떼면 분석 시작' : '버튼을 누르고 발음하세요',
          style: TextStyle(
            fontSize: 13,
            color: _recording ? AppColors.wrong : AppColors.textSecondary,
            fontWeight: _recording ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildSttResult() {
    if (_recognizedText.isEmpty && !_recording) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('인식된 발음',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(
            _recognizedText.isEmpty ? '듣는 중...' : _recognizedText,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: _recognizedText.isEmpty ? AppColors.textSecondary : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResult() {
    final r = _result!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(15), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.analytics_outlined, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              const Text('발음 분석 결과',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              const Spacer(),
              _scoreChip(r.combinedScore),
            ],
          ),
          const SizedBox(height: 20),
          _scoreBar('종합 점수', r.combinedScore, AppColors.primary),
          const SizedBox(height: 12),
          _scoreBar('음향 유사도', r.acousticScore, const Color(0xFF1565C0)),
          const SizedBox(height: 12),
          _scoreBar('텍스트 일치도', r.textScore, const Color(0xFF2E7D32)),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _feedbackBg(r.combinedScore),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(_feedbackIcon(r.combinedScore), color: _feedbackColor(r.combinedScore), size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(r.feedback,
                      style: TextStyle(color: _feedbackColor(r.combinedScore), fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
          if (r.recognizedText.isNotEmpty) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _compareChip('내 발음', r.recognizedText, AppColors.textSecondary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _compareChip('정답', r.expectedText, AppColors.primary),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _scoreBar(String label, double score, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
            Text('${score.toStringAsFixed(1)}점',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: score / 100,
            minHeight: 8,
            backgroundColor: color.withAlpha(30),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _scoreChip(double score) {
    final color = score >= 75 ? AppColors.correct : score >= 50 ? AppColors.gold : AppColors.wrong;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text('${score.toStringAsFixed(0)}점',
          style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14)),
    );
  }

  Widget _compareChip(String label, String text, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withAlpha(15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(text, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Color _feedbackBg(double score) =>
      score >= 75 ? AppColors.correctBg : score >= 50 ? AppColors.goldLight : AppColors.wrongBg;

  Color _feedbackColor(double score) =>
      score >= 75 ? AppColors.correct : score >= 50 ? AppColors.gold : AppColors.wrong;

  IconData _feedbackIcon(double score) =>
      score >= 75 ? Icons.emoji_events : score >= 50 ? Icons.thumb_up : Icons.school;

  Widget _buildNavigation() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _index > 0 ? _prevWord : null,
            icon: const Icon(Icons.arrow_back_ios, size: 16),
            label: const Text('이전'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _index < widget.words.length - 1 ? _nextWord : null,
            icon: const Text('다음'),
            label: const Icon(Icons.arrow_forward_ios, size: 16),
          ),
        ),
      ],
    );
  }
}
