import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'game_screen.dart';
import 'web_page_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _bestScore = 0;

  @override
  void initState() {
    super.initState();
    _loadBestScore();
  }

  Future<void> _loadBestScore() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _bestScore = prefs.getInt('best_score') ?? 0);
  }

  Future<void> _openGame() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const GameScreen()),
    );
    _loadBestScore();
  }

  void _openPrivacy() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const WebPageScreen(
          title: 'Privacy Policy',
          url: 'https://coopsprrint.com/privacy-policy.html',
        ),
      ),
    );
  }

  void _openSupport() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const WebPageScreen(
          title: 'Support',
          url: 'https://coopsprrint.com/support.html',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/bg1_asset.webp', fit: BoxFit.cover),
          Container(color: Colors.black.withValues(alpha: 0.25)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Image.asset(
                      'assets/Game_Name.webp',
                      fit: BoxFit.contain,
                      height: 140,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _BestScoreBadge(best: _bestScore),
                  const Spacer(),
                  _MenuButton(
                    label: 'Play',
                    icon: Icons.play_arrow_rounded,
                    onTap: _openGame,
                    primary: true,
                  ),
                  const SizedBox(height: 16),
                  _MenuButton(
                    label: 'Privacy Policy',
                    icon: Icons.privacy_tip_rounded,
                    onTap: _openPrivacy,
                  ),
                  const SizedBox(height: 16),
                  _MenuButton(
                    label: 'Support',
                    icon: Icons.support_agent_rounded,
                    onTap: _openSupport,
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BestScoreBadge extends StatelessWidget {
  const _BestScoreBadge({required this.best});
  final int best;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.emoji_events, color: Color(0xFFFFD54F), size: 22),
          const SizedBox(width: 8),
          Text(
            'Best: $best',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.primary = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final gradient = primary
        ? const LinearGradient(
            colors: [Color(0xFFFFD54F), Color(0xFFFF7A00)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : const LinearGradient(
            colors: [Color(0xFF7EC8E3), Color(0xFF2E86AB)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: primary ? 74 : 64,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: primary ? 32 : 26),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: primary ? 26 : 20,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.1,
                shadows: const [
                  Shadow(
                    offset: Offset(0, 2),
                    blurRadius: 4,
                    color: Color(0xAA000000),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
