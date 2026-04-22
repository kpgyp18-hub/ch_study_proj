import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../pronunciation/presentation/pages/pronunciation_page.dart';
import '../../data/vocabulary_repository.dart';
import '../../domain/models/word.dart';
import 'flashcard_page.dart';
import 'quiz_page.dart';

class VocabularyListPage extends StatefulWidget {
  final AppConfig? config;
  const VocabularyListPage({super.key, this.config});

  @override
  State<VocabularyListPage> createState() => _VocabularyListPageState();
}

class _VocabularyListPageState extends State<VocabularyListPage> {
  final _repo = VocabularyRepository();
  late Future<List<Word>> _wordsFuture;

  @override
  void initState() {
    super.initState();
    _wordsFuture = _repo.loadHsk1();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Word>>(
        future: _wordsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('오류: ${snapshot.error}'));
          }

          final words = snapshot.data!;
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 120,
                title: const Text('HSK1 단어장'),
                flexibleSpace: FlexibleSpaceBar(
                  collapseMode: CollapseMode.pin,
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.primaryDark, AppColors.primary],
                      ),
                    ),
                    child: SafeArea(
                      child: Align(
                        alignment: Alignment.bottomLeft,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                          child: Text('총 ${words.length}개 단어',
                              style: const TextStyle(fontSize: 13, color: Colors.white70)),
                        ),
                      ),
                    ),
                  ),
                ),
                actions: [
                  IconButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => FlashcardPage(words: words)),
                    ),
                    icon: const Icon(Icons.style),
                    tooltip: '플래시카드',
                  ),
                  IconButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => QuizPage(words: words)),
                    ),
                    icon: const Icon(Icons.quiz),
                    tooltip: '퀴즈',
                  ),
                  if (widget.config != null)
                    IconButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PronunciationPage(
                            config: widget.config!,
                            words: words,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.mic),
                      tooltip: '발음 연습',
                    ),
                ],
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _WordCard(word: words[index], index: index),
                    childCount: words.length,
                  ),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FutureBuilder<List<Word>>(
        future: _wordsFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const SizedBox.shrink();
          return FloatingActionButton.extended(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => FlashcardPage(words: snapshot.data!)),
            ),
            backgroundColor: AppColors.primary,
            icon: const Icon(Icons.style, color: Colors.white),
            label: const Text('플래시카드', style: TextStyle(color: Colors.white)),
          );
        },
      ),
    );
  }
}

class _WordCard extends StatelessWidget {
  final Word word;
  final int index;

  const _WordCard({required this.word, required this.index});

  static const _levelColors = [
    Color(0xFFFFEDED),
    Color(0xFFFFF8E1),
    Color(0xFFE8F5E9),
    Color(0xFFE3F2FD),
    Color(0xFFF3E5F5),
  ];

  static const _levelTextColors = [
    AppColors.primary,
    AppColors.gold,
    Color(0xFF2E7D32),
    Color(0xFF1565C0),
    Color(0xFF6A1B9A),
  ];

  @override
  Widget build(BuildContext context) {
    final colorIdx = index % _levelColors.length;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _levelColors[colorIdx],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  word.hanzi,
                  style: TextStyle(
                    fontSize: word.hanzi.length > 2 ? 14 : 18,
                    fontWeight: FontWeight.bold,
                    color: _levelTextColors[colorIdx],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(word.pinyin,
                      style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                  const SizedBox(height: 2),
                  Text(word.meaning,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEDED),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${index + 1}',
                style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
