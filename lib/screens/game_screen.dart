import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../game/game_assets.dart';
import '../game/game_painter.dart';
import '../game/game_state.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  final GameAssets _assets = GameAssets();
  final ValueNotifier<int> _frame = ValueNotifier<int>(0);
  final ValueNotifier<_HudSnapshot> _hud = ValueNotifier<_HudSnapshot>(
    _HudSnapshot.empty(),
  );

  GameState? _game;
  Ticker? _ticker;
  Duration _last = Duration.zero;
  double _hudAcc = 0;

  bool _paused = false;
  bool _finished = false;
  bool _assetsReady = false;
  int _best = 0;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    _best = prefs.getInt('best_score') ?? 0;
    await _assets.load();
    if (!mounted) return;
    setState(() => _assetsReady = true);
    _ticker = createTicker(_tick)..start();
  }

  void _tick(Duration elapsed) {
    if (_game == null) return;
    if (_last == Duration.zero) {
      _last = elapsed;
      return;
    }
    var dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (dt > 1 / 30) dt = 1 / 30;

    if (!_paused && !_finished) {
      _game!.update(dt);
      _frame.value = _frame.value + 1;

      _hudAcc += dt;
      if (_hudAcc >= 0.1) {
        _hudAcc = 0;
        _hud.value = _HudSnapshot.of(_game!);
      }

      if (!_game!.running && !_finished) {
        _finished = true;
        _hud.value = _HudSnapshot.of(_game!);
        _saveBest();
      }
    }
  }

  Future<void> _saveBest() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt('best_score') ?? 0;
    if (_game!.score > current) {
      await prefs.setInt('best_score', _game!.score);
      if (mounted) setState(() => _best = _game!.score);
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _frame.dispose();
    _hud.dispose();
    super.dispose();
  }

  void _restart() {
    setState(() {
      _finished = false;
      _paused = false;
      _game = null;
      _last = Duration.zero;
      _hud.value = _HudSnapshot.empty();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (!_assetsReady) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFFFF7A00)),
              );
            }
            _game ??= GameState(
              width: constraints.maxWidth,
              height: constraints.maxHeight,
            );
            final game = _game!;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanUpdate: (d) => game.setTarget(d.localPosition.dx),
              onPanDown: (d) => game.setTarget(d.localPosition.dx),
              onTapDown: (d) => game.setTarget(d.localPosition.dx),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RepaintBoundary(
                    child: CustomPaint(
                      painter: GamePainter(
                        game: game,
                        assets: _assets,
                        repaint: _frame,
                      ),
                      size: Size(constraints.maxWidth, constraints.maxHeight),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: RepaintBoundary(
                      child: _HudBar(
                        hud: _hud,
                        best: _best,
                        paused: _paused,
                        onPauseToggle: () =>
                            setState(() => _paused = !_paused),
                      ),
                    ),
                  ),
                  if (_paused && !_finished) _buildPauseOverlay(),
                  if (_finished) _buildGameOverOverlay(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPauseOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black54,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Paused',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 24),
              _OverlayButton(
                label: 'Resume',
                icon: Icons.play_arrow,
                onTap: () => setState(() => _paused = false),
              ),
              const SizedBox(height: 12),
              _OverlayButton(
                label: 'Quit',
                icon: Icons.home,
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGameOverOverlay() {
    final g = _game!;
    return Positioned.fill(
      child: Container(
        color: Colors.black87,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Run Complete!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 20),
              _StatRow(label: 'Score', value: '${g.score}'),
              _StatRow(label: 'Chickens', value: '${g.chickens}'),
              _StatRow(label: 'Eggs', value: '${g.eggs}'),
              _StatRow(label: 'Coins', value: '${g.coins}'),
              _StatRow(label: 'Best Streak', value: '${g.maxStreak}'),
              _StatRow(label: 'Best Ever', value: '$_best'),
              const SizedBox(height: 24),
              _OverlayButton(
                label: 'Play Again',
                icon: Icons.replay,
                onTap: _restart,
              ),
              const SizedBox(height: 12),
              _OverlayButton(
                label: 'Home',
                icon: Icons.home,
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

@immutable
class _HudSnapshot {
  const _HudSnapshot({
    required this.score,
    required this.chickens,
    required this.eggs,
    required this.coins,
    required this.streak,
    required this.timeLeft,
  });

  factory _HudSnapshot.empty() => const _HudSnapshot(
        score: 0,
        chickens: 0,
        eggs: 0,
        coins: 0,
        streak: 0,
        timeLeft: 60,
      );

  factory _HudSnapshot.of(GameState g) => _HudSnapshot(
        score: g.score,
        chickens: g.chickens,
        eggs: g.eggs,
        coins: g.coins,
        streak: g.streak,
        timeLeft: g.timeLeft.ceil(),
      );

  final int score;
  final int chickens;
  final int eggs;
  final int coins;
  final int streak;
  final int timeLeft;

  @override
  bool operator ==(Object other) =>
      other is _HudSnapshot &&
      other.score == score &&
      other.chickens == chickens &&
      other.eggs == eggs &&
      other.coins == coins &&
      other.streak == streak &&
      other.timeLeft == timeLeft;

  @override
  int get hashCode =>
      Object.hash(score, chickens, eggs, coins, streak, timeLeft);
}

class _HudBar extends StatelessWidget {
  const _HudBar({
    required this.hud,
    required this.best,
    required this.paused,
    required this.onPauseToggle,
  });

  final ValueListenable<_HudSnapshot> hud;
  final int best;
  final bool paused;
  final VoidCallback onPauseToggle;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<_HudSnapshot>(
      valueListenable: hud,
      builder: (context, snap, _) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.55),
                Colors.black.withValues(alpha: 0.0),
              ],
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: onPauseToggle,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Icon(
                        paused ? Icons.play_arrow : Icons.pause,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  _HudChip(
                    icon: Icons.timer,
                    color: Colors.orangeAccent,
                    text: '${snap.timeLeft}s',
                  ),
                  _HudChip(
                    icon: Icons.emoji_events,
                    color: const Color(0xFFFFD54F),
                    text: 'Best $best',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _HudChip(
                    icon: Icons.star,
                    color: Colors.white,
                    text: '${snap.score}',
                  ),
                  _HudChip(
                    icon: Icons.pets,
                    color: Colors.white,
                    text: '${snap.chickens}',
                  ),
                  _HudChip(
                    icon: Icons.egg_alt,
                    color: Colors.white,
                    text: '${snap.eggs}',
                  ),
                  _HudChip(
                    icon: Icons.monetization_on,
                    color: const Color(0xFFFFC107),
                    text: '${snap.coins}',
                  ),
                  if (snap.streak > 1)
                    _HudChip(
                      icon: Icons.local_fire_department,
                      color: Colors.redAccent,
                      text: 'x${snap.streak}',
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HudChip extends StatelessWidget {
  const _HudChip({required this.icon, required this.color, required this.text});
  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 18),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _OverlayButton extends StatelessWidget {
  const _OverlayButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFD54F), Color(0xFFFF7A00)],
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white, width: 3),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
