import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/health_api.dart';
import '../../../../core/state/user_session.dart';
import '../../../../core/theme/app_theme.dart';

class HomePage extends StatefulWidget {
  final AppConfig config;
  final UserSession session;

  const HomePage({super.key, required this.config, required this.session});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final HealthApi _healthApi;
  String _healthStatus = '';
  bool _loadingHealth = false;

  @override
  void initState() {
    super.initState();
    _healthApi = HealthApi(widget.config);
  }

  Future<void> _checkBackend() async {
    setState(() => _loadingHealth = true);
    try {
      final result = await _healthApi.backendHealth();
      setState(() => _healthStatus = result);
    } catch (_) {
      setState(() => _healthStatus = 'connection failed');
    } finally {
      setState(() => _loadingHealth = false);
    }
  }

  Future<void> _logout() async {
    await widget.session.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildUserCard(),
                const SizedBox(height: 24),
                _buildSectionTitle('학습 메뉴'),
                const SizedBox(height: 12),
                _buildLearningMenu(),
                const SizedBox(height: 24),
                _buildSectionTitle('계정'),
                const SizedBox(height: 12),
                _buildAccountMenu(),
                const SizedBox(height: 24),
                _buildSectionTitle('개발자'),
                const SizedBox(height: 12),
                _buildDevCard(),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 160,
      pinned: true,
      backgroundColor: AppColors.primary,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primaryDark, AppColors.primary],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('中', style: TextStyle(fontSize: 40, color: Colors.white24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('중국어 학습', style: TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold)),
                  Text(widget.config.environment.name.toUpperCase(),
                      style: const TextStyle(fontSize: 12, color: Colors.white54, letterSpacing: 2)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUserCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ListenableBuilder(
          listenable: widget.session,
          builder: (context, _) {
            final isAuth = widget.session.isAuthenticated;
            return Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: isAuth ? AppColors.primary : Colors.grey.shade300,
                  child: Icon(isAuth ? Icons.person : Icons.person_outline,
                      color: Colors.white, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAuth ? widget.session.userId ?? '사용자' : '로그인이 필요합니다',
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        isAuth ? '학습 중' : '게스트',
                        style: TextStyle(fontSize: 13, color: isAuth ? AppColors.primary : AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                if (isAuth)
                  OutlinedButton(
                    onPressed: _logout,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    ),
                    child: const Text('로그아웃', style: TextStyle(fontSize: 13)),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
            color: AppColors.textSecondary, letterSpacing: 0.8));
  }

  Widget _buildLearningMenu() {
    return Card(
      child: Column(
        children: [
          _menuTile(
            icon: Icons.menu_book,
            iconBg: const Color(0xFFFFEDED),
            iconColor: AppColors.primary,
            title: 'HSK1 단어장',
            subtitle: '90개 필수 단어',
            onTap: () => Navigator.pushNamed(context, '/vocabulary'),
          ),
          const Divider(),
          _menuTile(
            icon: Icons.mic,
            iconBg: const Color(0xFFF3E5F5),
            iconColor: const Color(0xFF7B1FA2),
            title: '발음 연습',
            subtitle: 'STT + 음향 분석으로 채점',
            onTap: () => Navigator.pushNamed(context, '/pronunciation'),
          ),
          const Divider(),
          _menuTile(
            icon: Icons.bar_chart,
            iconBg: const Color(0xFFE3F2FD),
            iconColor: const Color(0xFF1565C0),
            title: '학습 진도',
            subtitle: '내 학습 기록 보기',
            onTap: () => Navigator.pushNamed(context, '/progress'),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountMenu() {
    return Card(
      child: Column(
        children: [
          _menuTile(
            icon: Icons.login,
            iconBg: const Color(0xFFE8F5E9),
            iconColor: const Color(0xFF2E7D32),
            title: '로그인',
            subtitle: '계정으로 로그인',
            onTap: () => Navigator.pushNamed(context, '/login'),
          ),
          const Divider(),
          _menuTile(
            icon: Icons.person_add,
            iconBg: AppColors.goldLight,
            iconColor: AppColors.gold,
            title: '회원가입',
            subtitle: '새 계정 만들기',
            onTap: () => Navigator.pushNamed(context, '/signup'),
          ),
        ],
      ),
    );
  }

  Widget _buildDevCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.developer_mode, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 6),
                const Text('백엔드 연결', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const Spacer(),
                if (_healthStatus.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _healthStatus.contains('fail') ? AppColors.wrongBg : AppColors.correctBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _healthStatus,
                      style: TextStyle(
                        fontSize: 12,
                        color: _healthStatus.contains('fail') ? AppColors.wrong : AppColors.correct,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(widget.config.apiBaseUrl,
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontFamily: 'monospace')),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _loadingHealth ? null : _checkBackend,
                icon: _loadingHealth
                    ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.wifi_tethering, size: 16),
                label: Text(_loadingHealth ? '확인 중...' : '연결 확인'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuTile({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: iconColor, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
    );
  }
}
