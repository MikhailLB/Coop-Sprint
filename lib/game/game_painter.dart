import 'package:flutter/material.dart';

import 'game_assets.dart';
import 'game_state.dart';

class GamePainter extends CustomPainter {
  GamePainter({
    required this.game,
    required this.assets,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final GameState game;
  final GameAssets assets;

  final Paint _imgPaint = Paint()..filterQuality = FilterQuality.medium;

  @override
  void paint(Canvas canvas, Size size) {
    _paintBackground(canvas, size);
    _paintEntities(canvas, size);
    _paintFarmer(canvas, size);
    _paintFloaters(canvas, size);
  }

  void _paintBackground(Canvas canvas, Size size) {
    final img = assets.bgForIndex(game.backgroundIndex);
    if (img == null) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = const Color(0xFF87CEEB),
      );
      return;
    }
    final offset = game.bgScroll % size.height;
    final src = Rect.fromLTWH(
      0,
      0,
      img.width.toDouble(),
      img.height.toDouble(),
    );
    final dst1 = Rect.fromLTWH(0, offset - size.height, size.width, size.height);
    final dst2 = Rect.fromLTWH(0, offset, size.width, size.height);
    canvas.drawImageRect(img, src, dst1, _imgPaint);
    canvas.drawImageRect(img, src, dst2, _imgPaint);
  }

  void _paintEntities(Canvas canvas, Size size) {
    for (final e in game.entities) {
      final img = assets.forEntity(e.type);
      if (img == null) continue;
      final half = e.size / 2;
      final src = Rect.fromLTWH(
        0,
        0,
        img.width.toDouble(),
        img.height.toDouble(),
      );
      if (e.rotation != 0) {
        canvas.save();
        canvas.translate(e.x, e.y);
        canvas.rotate(e.rotation);
        canvas.drawImageRect(
          img,
          src,
          Rect.fromLTWH(-half, -half, e.size, e.size),
          _imgPaint,
        );
        canvas.restore();
      } else {
        canvas.drawImageRect(
          img,
          src,
          Rect.fromLTWH(e.x - half, e.y - half, e.size, e.size),
          _imgPaint,
        );
      }
    }
  }

  void _paintFarmer(Canvas canvas, Size size) {
    final img = game.farmerFrame ? assets.farmer2 : assets.farmer1;
    if (img == null) return;
    final half = game.farmerSize / 2;
    final src = Rect.fromLTWH(
      0,
      0,
      img.width.toDouble(),
      img.height.toDouble(),
    );
    canvas.drawImageRect(
      img,
      src,
      Rect.fromLTWH(
        game.farmerX - half,
        game.farmerY - half,
        game.farmerSize,
        game.farmerSize,
      ),
      _imgPaint,
    );
  }

  void _paintFloaters(Canvas canvas, Size size) {
    for (final f in game.floaters) {
      final opacity = f.life.clamp(0.0, 1.0);
      final tp = TextPainter(
        text: TextSpan(
          text: f.text,
          style: TextStyle(
            color: f.color.withValues(alpha: opacity),
            fontSize: 22,
            fontWeight: FontWeight.w900,
            shadows: [
              Shadow(
                offset: const Offset(0, 2),
                blurRadius: 3,
                color: Colors.black.withValues(alpha: opacity),
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout();
      tp.paint(canvas, Offset(f.x - tp.width / 2, f.y - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
