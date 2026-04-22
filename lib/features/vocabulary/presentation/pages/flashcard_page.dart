import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/models/word.dart';

class FlashcardPage extends StatefulWidget {
  final List<Word> words;

  const FlashcardPage({super.key, required this.words});

  @override
  State<FlashcardPage> createState() => _FlashcardPageState();
}

class _FlashcardPageState extends State<FlashcardPage> with SingleTickerProviderStateMixin {
  int _index = 0;
  bool _flipped = false;
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 350),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Word get _current => widget.words[_index];

  Future<void> _flip() async {
    if (_controller.isAnimating) return;
    if (_flipped) {
      await _controller.reverse();
    } else {
      await _controller.forward();
    }
    setState(() => _flipped = !_flipped);
  }

  void _navigate(int delta) {
    final next = _index + delta;
    if (next < 0 || next >= widget.words.length) return;
    _controller.reset();
    setState(() {
      _index = next;
      _flipped = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.words.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text('플래시카드 ${_index + 1} / $total'),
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
          const SizedBox(height: 40),
          Expanded(
            child: Center(
              child: GestureDetector(
                onTap: _flip,
                child: AnimatedBuilder(
                  animation: _animation,
                  builder: (context, _) {
                    final isFront = _animation.value < 0.5;
                    final angle = _animation.value * 3.14159;
                    return Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateY(angle),
                      child: isFront ? _buildFront() : _buildBack(),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _buildHint(),
          const SizedBox(height: 28),
          _buildNavigation(total),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildFront() {
    return _CardShell(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFB71C1C), AppColors.primary],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _current.hanzi,
            style: const TextStyle(fontSize: 72, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(30),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _current.pinyin,
              style: const TextStyle(fontSize: 22, color: Colors.white, letterSpacing: 1),
            ),
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.touch_app, color: Colors.white38, size: 18),
              const SizedBox(width: 6),
              const Text('탭해서 뜻 보기', style: TextStyle(color: Colors.white38, fontSize: 13)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBack() {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()..rotateY(3.14159),
      child: _CardShell(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE65100), Color(0xFFF9A825)],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _current.meaning,
              style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(30),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _current.hanzi,
                style: const TextStyle(fontSize: 28, color: Colors.white70, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHint() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _dot(active: !_flipped),
        const SizedBox(width: 6),
        _dot(active: _flipped),
      ],
    );
  }

  Widget _dot({required bool active}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: active ? 20 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: active ? AppColors.primary : Colors.grey.shade300,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _buildNavigation(int total) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _index > 0 ? () => _navigate(-1) : null,
              icon: const Icon(Icons.arrow_back_ios, size: 16),
              label: const Text('이전'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _index < total - 1 ? () => _navigate(1) : null,
              icon: const Text('다음'),
              label: const Icon(Icons.arrow_forward_ios, size: 16),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardShell extends StatelessWidget {
  final Gradient gradient;
  final Widget child;

  const _CardShell({required this.gradient, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      height: 380,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(60),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}
