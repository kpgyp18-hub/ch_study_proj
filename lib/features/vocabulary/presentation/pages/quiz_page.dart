import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/models/word.dart';

class QuizPage extends StatefulWidget {
  final List<Word> words;

  const QuizPage({super.key, required this.words});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  static const _choiceCount = 4;
  final _rng = Random();

  late List<Word> _deck;
  int _index = 0;
  int _score = 0;
  int? _selected;
  bool _answered = false;
  late List<Word> _choices;

  @override
  void initState() {
    super.initState();
    _deck = [...widget.words]..shuffle(_rng);
    _buildChoices();
  }

  Word get _question => _deck[_index];

  void _buildChoices() {
    final others = widget.words.where((w) => w.id != _question.id).toList()..shuffle(_rng);
    _choices = [_question, ...others.take(_choiceCount - 1)]..shuffle(_rng);
  }

  void _answer(int idx) {
    if (_answered) return;
    final correct = _choices[idx].id == _question.id;
    setState(() {
      _selected = idx;
      _answered = true;
      if (correct) _score++;
    });
  }

  void _next() {
    if (_index < _deck.length - 1) {
      setState(() {
        _index++;
        _selected = null;
        _answered = false;
        _buildChoices();
      });
    } else {
      _showResult();
    }
  }

  void _showResult() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: _scoreColor().withAlpha(30),
                  shape: BoxShape.circle,
                ),
                child: Icon(_scoreIcon(), color: _scoreColor(), size: 40),
              ),
              const SizedBox(height: 20),
              const Text('퀴즈 완료!',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              RichText(
                text: TextSpan(
                  style: DefaultTextStyle.of(context).style,
                  children: [
                    TextSpan(
                      text: '$_score',
                      style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: _scoreColor()),
                    ),
                    TextSpan(
                      text: ' / ${_deck.length}',
                      style: const TextStyle(fontSize: 24, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(_scoreComment(),
                  style: const TextStyle(fontSize: 15, color: AppColors.textSecondary)),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pop(context);
                      },
                      child: const Text('나가기'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _restart();
                      },
                      child: const Text('다시 풀기'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _scoreColor() {
    final r = _score / _deck.length;
    if (r >= 0.8) return AppColors.correct;
    if (r >= 0.5) return AppColors.gold;
    return AppColors.wrong;
  }

  IconData _scoreIcon() {
    final r = _score / _deck.length;
    if (r >= 0.8) return Icons.emoji_events;
    if (r >= 0.5) return Icons.thumb_up;
    return Icons.school;
  }

  String _scoreComment() {
    final r = _score / _deck.length;
    if (r >= 0.9) return '완벽해요! 대단해요!';
    if (r >= 0.7) return '잘 했어요!';
    if (r >= 0.5) return '조금 더 연습해봐요.';
    return '단어를 더 외워봐요!';
  }

  void _restart() {
    setState(() {
      _deck = [...widget.words]..shuffle(_rng);
      _index = 0;
      _score = 0;
      _selected = null;
      _answered = false;
      _buildChoices();
    });
  }

  @override
  Widget build(BuildContext context) {
    final total = _deck.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text('퀴즈 ${_index + 1} / $total'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.star, size: 16, color: Colors.white),
                const SizedBox(width: 4),
                Text('$_score', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              ],
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: LinearProgressIndicator(
            value: (_index + 1) / total,
            backgroundColor: Colors.white24,
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            minHeight: 3,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  _buildQuestionCard(),
                  const SizedBox(height: 24),
                  ...List.generate(_choices.length, _buildChoice),
                ],
              ),
            ),
          ),
          if (_answered) _buildNextButton(total),
        ],
      ),
    );
  }

  Widget _buildQuestionCard() {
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
          const Text('이 뜻에 맞는 한자는?',
              style: TextStyle(fontSize: 13, color: Colors.white60, letterSpacing: 0.5)),
          const SizedBox(height: 12),
          Text(
            _question.meaning,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildChoice(int i) {
    final word = _choices[i];
    final isCorrect = word.id == _question.id;
    final isSelected = _selected == i;

    Color bgColor = Colors.white;
    Color borderColor = Colors.transparent;
    Color textColor = AppColors.textPrimary;
    Widget? trailingIcon;

    if (_answered) {
      if (isCorrect) {
        bgColor = AppColors.correctBg;
        borderColor = AppColors.correct;
        textColor = AppColors.correct;
        trailingIcon = const Icon(Icons.check_circle, color: AppColors.correct, size: 22);
      } else if (isSelected) {
        bgColor = AppColors.wrongBg;
        borderColor = AppColors.wrong;
        textColor = AppColors.wrong;
        trailingIcon = const Icon(Icons.cancel, color: AppColors.wrong, size: 22);
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(10),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _answered ? null : () => _answer(i),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: _answered && isCorrect
                          ? AppColors.correct
                          : _answered && isSelected
                              ? AppColors.wrong
                              : const Color(0xFFEEEEEE),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        String.fromCharCode(65 + i),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: (_answered && (isCorrect || isSelected)) ? Colors.white : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    word.hanzi,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    word.pinyin,
                    style: TextStyle(
                      fontSize: 14,
                      color: _answered ? textColor.withAlpha(150) : AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  if (trailingIcon != null) trailingIcon,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNextButton(int total) {
    return Container(
      color: const Color(0xFFF5F5F5),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _next,
          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
          child: Text(
            _index < _deck.length - 1 ? '다음 문제 →' : '결과 보기',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
