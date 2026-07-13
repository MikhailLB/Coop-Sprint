import 'dart:math';
import 'package:flutter/material.dart';

enum EntityType { chickenWhite, chickenRed, chickenGold, egg, eggGold, coin, hay }

class Entity {
  Entity({
    required this.type,
    required this.x,
    required this.y,
    required this.size,
    this.vx = 0,
    this.vy = 0,
    this.rotation = 0,
    this.spin = 0,
  });

  EntityType type;
  double x;
  double y;
  double size;
  double vx;
  double vy;
  double rotation;
  double spin;

  bool collected = false;

  int get value {
    switch (type) {
      case EntityType.chickenWhite:
        return 20;
      case EntityType.chickenRed:
        return 50;
      case EntityType.chickenGold:
        return 150;
      case EntityType.egg:
        return 10;
      case EntityType.eggGold:
        return 40;
      case EntityType.coin:
        return 5;
      case EntityType.hay:
        return 0;
    }
  }

  Rect rect() => Rect.fromCenter(center: Offset(x, y), width: size, height: size);
}

class FloatingText {
  FloatingText({required this.text, required this.x, required this.y, required this.color});
  String text;
  double x;
  double y;
  Color color;
  double life = 1.0;
}

class GameState {
  GameState({required this.width, required this.height}) {
    farmerX = width / 2;
    farmerY = height - height * 0.18;
    farmerSize = width * 0.22;
  }

  final double width;
  final double height;
  final Random _rand = Random();

  double farmerX = 0;
  double farmerY = 0;
  double farmerSize = 0;
  double targetX = 0;
  bool farmerFrame = false;
  double frameTimer = 0;

  double scrollSpeed = 260;
  double baseScrollSpeed = 260;
  double spawnTimer = 0;
  double spawnInterval = 0.55;
  double bgScroll = 0;

  int score = 0;
  int coins = 0;
  int eggs = 0;
  int chickens = 0;
  int streak = 0;
  int maxStreak = 0;
  double streakTimer = 0;

  double timeLeft = 60;
  bool running = true;

  final List<Entity> entities = [];
  final List<FloatingText> floaters = [];

  int backgroundIndex = 0;
  double backgroundSwapTimer = 0;

  void setTarget(double x) {
    targetX = x.clamp(farmerSize / 2, width - farmerSize / 2);
  }

  void update(double dt) {
    if (!running) return;

    timeLeft -= dt;
    if (timeLeft <= 0) {
      timeLeft = 0;
      running = false;
      return;
    }

    scrollSpeed = baseScrollSpeed + (60 - timeLeft) * 3.2;
    scrollSpeed = scrollSpeed.clamp(baseScrollSpeed, 520);
    spawnInterval = (0.6 - (60 - timeLeft) * 0.005).clamp(0.28, 0.75);

    frameTimer += dt;
    if (frameTimer > 0.12) {
      frameTimer = 0;
      farmerFrame = !farmerFrame;
    }

    final dx = targetX - farmerX;
    farmerX += dx * min(1.0, dt * 12);

    bgScroll += scrollSpeed * dt * 0.5;
    backgroundSwapTimer += dt;
    if (backgroundSwapTimer > 15) {
      backgroundSwapTimer = 0;
      backgroundIndex = (backgroundIndex + 1) % 3;
    }

    spawnTimer += dt;
    if (spawnTimer >= spawnInterval) {
      spawnTimer = 0;
      _spawn();
    }

    for (final e in entities) {
      e.y += (scrollSpeed + e.vy) * dt;
      e.x += e.vx * dt;
      if (e.type == EntityType.chickenWhite ||
          e.type == EntityType.chickenRed ||
          e.type == EntityType.chickenGold) {
        if (_rand.nextDouble() < 0.02) {
          e.vx = (_rand.nextDouble() - 0.5) * _chickenSpeed(e.type);
        }
        if (e.x < e.size / 2 || e.x > width - e.size / 2) {
          e.vx = -e.vx;
          e.x = e.x.clamp(e.size / 2, width - e.size / 2);
        }
      }
      e.rotation += e.spin * dt;
    }

    entities.removeWhere((e) => e.collected || e.y > height + 80);

    final farmerRect = Rect.fromCenter(
      center: Offset(farmerX, farmerY),
      width: farmerSize * 0.7,
      height: farmerSize * 0.7,
    );

    for (final e in entities) {
      if (e.collected) continue;
      if (farmerRect.overlaps(e.rect())) {
        _collect(e);
      }
    }

    streakTimer -= dt;
    if (streakTimer <= 0 && streak > 0) {
      streak = 0;
    }

    for (final f in floaters) {
      f.y -= 60 * dt;
      f.life -= dt * 1.2;
    }
    floaters.removeWhere((f) => f.life <= 0);
  }

  double _chickenSpeed(EntityType t) {
    switch (t) {
      case EntityType.chickenWhite:
        return 60;
      case EntityType.chickenRed:
        return 140;
      case EntityType.chickenGold:
        return 220;
      default:
        return 0;
    }
  }

  void _collect(Entity e) {
    e.collected = true;
    final bonusMultiplier = 1 + (streak ~/ 5) * 0.5;
    final gained = (e.value * bonusMultiplier).round();

    Color color = Colors.white;
    switch (e.type) {
      case EntityType.chickenWhite:
      case EntityType.chickenRed:
      case EntityType.chickenGold:
        chickens += 1;
        streak += 1;
        maxStreak = max(maxStreak, streak);
        streakTimer = 2.2;
        color = e.type == EntityType.chickenGold
            ? const Color(0xFFFFD54F)
            : Colors.white;
        break;
      case EntityType.egg:
      case EntityType.eggGold:
        eggs += 1;
        color = e.type == EntityType.eggGold
            ? const Color(0xFFFFD54F)
            : Colors.white;
        break;
      case EntityType.coin:
        coins += 1;
        color = const Color(0xFFFFC107);
        break;
      case EntityType.hay:
        score = max(0, score - 25);
        streak = 0;
        floaters.add(FloatingText(
          text: '-25',
          x: e.x,
          y: e.y,
          color: Colors.redAccent,
        ));
        return;
    }

    score += gained;
    floaters.add(FloatingText(
      text: '+$gained',
      x: e.x,
      y: e.y,
      color: color,
    ));
  }

  void _spawn() {
    final roll = _rand.nextDouble();
    EntityType type;
    if (roll < 0.28) {
      type = EntityType.coin;
    } else if (roll < 0.44) {
      type = EntityType.egg;
    } else if (roll < 0.50) {
      type = EntityType.eggGold;
    } else if (roll < 0.72) {
      type = EntityType.chickenWhite;
    } else if (roll < 0.88) {
      type = EntityType.chickenRed;
    } else if (roll < 0.94) {
      type = EntityType.chickenGold;
    } else {
      type = EntityType.hay;
    }

    final size = _sizeFor(type);
    final x = _rand.nextDouble() * (width - size) + size / 2;
    final vx = (type == EntityType.chickenWhite ||
            type == EntityType.chickenRed ||
            type == EntityType.chickenGold)
        ? (_rand.nextDouble() - 0.5) * _chickenSpeed(type)
        : 0.0;
    final vy = (type == EntityType.chickenGold)
        ? 40
        : (type == EntityType.chickenRed ? 20 : 0);
    final spin = type == EntityType.coin ? 3.5 : 0.0;

    entities.add(Entity(
      type: type,
      x: x,
      y: -size,
      size: size,
      vx: vx,
      vy: vy.toDouble(),
      spin: spin,
    ));
  }

  double _sizeFor(EntityType t) {
    switch (t) {
      case EntityType.chickenWhite:
        return width * 0.16;
      case EntityType.chickenRed:
        return width * 0.155;
      case EntityType.chickenGold:
        return width * 0.16;
      case EntityType.egg:
        return width * 0.09;
      case EntityType.eggGold:
        return width * 0.1;
      case EntityType.coin:
        return width * 0.1;
      case EntityType.hay:
        return width * 0.22;
    }
  }
}
