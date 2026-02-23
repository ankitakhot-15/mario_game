// lib/game/game_painter.dart
import 'package:flutter/material.dart';
import 'dart:math';
import 'models.dart';
import 'constants.dart';
import 'game_engine.dart';

class GamePainter extends CustomPainter {
  final GameEngine engine;
  final int tick;

  GamePainter(this.engine, this.tick);

  final Paint _paint = Paint();
  final TextPainter _tp = TextPainter(textDirection: TextDirection.ltr);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = engine.cameraX;
    // Sky gradient
    _drawSky(canvas, size, engine.levelData.skyColor);
    // Background decorations
    _drawBackgroundClouds(canvas, size, cx);
    _drawBackgroundBushes(canvas, size, cx);
    // Ground shadows
    _drawBlocks(canvas, cx);
    // Coins
    _drawCoins(canvas, cx);
    // Power-ups
    _drawPowerUps(canvas, cx);
    // Enemies
    _drawEnemies(canvas, cx);
    // Player
    _drawPlayer(canvas, cx, size);
    // Flag
    _drawFlag(canvas, cx, size);
    // Particles
    _drawParticles(canvas);
    // Score popups
    _drawScorePopups(canvas);
  }

  void _drawSky(Canvas canvas, Size size, Color skyColor) {
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        skyColor,
        skyColor.withBlue((skyColor.blue * 0.8).round()),
      ],
    );
    _paint.shader = gradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), _paint);
    _paint.shader = null;
  }

  void _drawBackgroundClouds(Canvas canvas, Size size, double cx) {
    final cloudPositions = [
      Offset(200 - cx * 0.3, size.height * 0.15),
      Offset(500 - cx * 0.3, size.height * 0.1),
      Offset(900 - cx * 0.3, size.height * 0.18),
      Offset(1300 - cx * 0.3, size.height * 0.12),
      Offset(1700 - cx * 0.3, size.height * 0.2),
      Offset(2200 - cx * 0.3, size.height * 0.14),
      Offset(2700 - cx * 0.3, size.height * 0.1),
      Offset(3200 - cx * 0.3, size.height * 0.16),
    ];
    for (final pos in cloudPositions) {
      if (pos.dx > -120 && pos.dx < size.width + 120) {
        _drawCloud(canvas, pos.dx, pos.dy);
      }
    }
  }

  void _drawCloud(Canvas canvas, double x, double y) {
    _paint.color = const Color(GameConstants.cloudWhite).withOpacity(0.9);
    _paint.style = PaintingStyle.fill;
    // Shadow
    _paint.color = Colors.black.withOpacity(0.08);
    canvas.drawCircle(Offset(x + 24, y + 28), 26, _paint);
    canvas.drawCircle(Offset(x + 52, y + 30), 32, _paint);
    canvas.drawCircle(Offset(x + 80, y + 28), 26, _paint);
    canvas.drawRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 2, y + 18, 104, 22), const Radius.circular(11)), _paint);

    _paint.color = const Color(GameConstants.cloudWhite);
    canvas.drawCircle(Offset(x + 22, y + 26), 26, _paint);
    canvas.drawCircle(Offset(x + 50, y + 28), 32, _paint);
    canvas.drawCircle(Offset(x + 78, y + 26), 26, _paint);
    canvas.drawRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 2, y + 16, 104, 22), const Radius.circular(11)), _paint);
  }

  void _drawBackgroundBushes(Canvas canvas, Size size, double cx) {
    final bushX = [300, 700, 1100, 1600, 2100, 2500, 3000];
    final ground = size.height - GameConstants.tileSize * 2;
    for (final bx in bushX) {
      final x = bx - cx * 0.7;
      if (x > -60 && x < size.width + 60) {
        _drawBush(canvas, x, ground - 20);
      }
    }
  }

  void _drawBush(Canvas canvas, double x, double y) {
    _paint.color = const Color(GameConstants.bushGreen).withOpacity(0.85);
    _paint.style = PaintingStyle.fill;
    canvas.drawCircle(Offset(x + 16, y + 14), 18, _paint);
    canvas.drawCircle(Offset(x + 36, y + 10), 22, _paint);
    canvas.drawCircle(Offset(x + 56, y + 14), 18, _paint);
    canvas.drawRect(Rect.fromLTWH(x, y + 14, 70, 14), _paint);
  }

  void _drawBlocks(Canvas canvas, double cx) {
    for (final block in engine.blocks) {
      final rx = block.x - cx;
      final ry = block.y + block.hitOffset;
      if (rx > -80 && rx < engine.screenWidth + 80) {
        switch (block.type) {
          case TileType.ground:
            _drawGroundBlock(canvas, rx, ry, block);
            break;
          case TileType.brick:
            _drawBrickBlock(canvas, rx, ry);
            break;
          case TileType.question:
            _drawQuestionBlock(canvas, rx, ry, block.hit);
            break;
          case TileType.hardBlock:
            _drawHardBlock(canvas, rx, ry);
            break;
          case TileType.pipe:
            _drawPipeBody(canvas, rx, ry);
            break;
          case TileType.pipeTop:
            _drawPipeTop(canvas, rx, ry);
            break;
          default:
            break;
        }
      }
    }
  }

  void _drawGroundBlock(Canvas canvas, double x, double y, Block block) {
    final T = GameConstants.tileSize;
    // Determine if top layer (grass)
    bool isTop = true;
    for (final other in engine.blocks) {
      if (other != block &&
          other.type == TileType.ground &&
          (other.y - block.y).abs() < 5 &&
          (other.x - block.x).abs() < 5 &&
          other.y < block.y) {
        isTop = false;
        break;
      }
    }

    if (isTop) {
      // Grass top
      _paint.color = const Color(GameConstants.groundTop);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(x, y, T, T),
          topLeft: const Radius.circular(3),
          topRight: const Radius.circular(3),
        ),
        _paint,
      );
      // Grass blades
      _paint.color = const Color(0xFF66BB6A);
      _paint.strokeWidth = 2;
      _paint.style = PaintingStyle.stroke;
      for (int i = 0; i < 5; i++) {
        canvas.drawLine(
          Offset(x + 6 + i * 9.0, y + 4),
          Offset(x + 4 + i * 9.0, y - 2),
          _paint,
        );
      }
      _paint.style = PaintingStyle.fill;
    } else {
      _paint.color = const Color(GameConstants.groundBrown);
      canvas.drawRect(Rect.fromLTWH(x, y, T, T), _paint);
    }

    // Grid lines
    _paint.color = Colors.black.withOpacity(0.15);
    _paint.style = PaintingStyle.stroke;
    _paint.strokeWidth = 1;
    canvas.drawRect(Rect.fromLTWH(x, y, T, T), _paint);
    _paint.style = PaintingStyle.fill;

    // Highlight
    _paint.color = Colors.white.withOpacity(0.08);
    canvas.drawRect(Rect.fromLTWH(x + 1, y + 1, T - 2, 3), _paint);
  }

  void _drawBrickBlock(Canvas canvas, double x, double y) {
    final T = GameConstants.tileSize;
    _paint.color = const Color(GameConstants.brickOrange);
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, T, T), const Radius.circular(2)),
        _paint);

    // Brick pattern
    _paint.color = const Color(0xFF8B3A00).withOpacity(0.6);
    _paint.strokeWidth = 2;
    _paint.style = PaintingStyle.stroke;
    // Horizontal lines
    canvas.drawLine(Offset(x, y + T / 2), Offset(x + T, y + T / 2), _paint);
    // Top row verticals
    canvas.drawLine(Offset(x + T / 2, y), Offset(x + T / 2, y + T / 2), _paint);
    // Bottom row verticals (offset)
    canvas.drawLine(Offset(x + T * 0.25, y + T / 2), Offset(x + T * 0.25, y + T), _paint);
    canvas.drawLine(Offset(x + T * 0.75, y + T / 2), Offset(x + T * 0.75, y + T), _paint);
    _paint.style = PaintingStyle.fill;

    // Highlight
    _paint.color = Colors.white.withOpacity(0.15);
    canvas.drawRect(Rect.fromLTWH(x + 1, y + 1, T - 2, 4), _paint);
  }

  void _drawQuestionBlock(Canvas canvas, double x, double y, bool hit) {
    final T = GameConstants.tileSize;
    final animated = (tick ~/ 10) % 4;

    _paint.color = hit
        ? const Color(0xFF9E9E9E)
        : Color.lerp(const Color(GameConstants.questionYellow),
                const Color(0xFFFF8F00), animated / 3.0)!;
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, T, T), const Radius.circular(4)),
        _paint);

    // Border
    _paint.color = hit ? Colors.grey[700]! : const Color(0xFFE65100);
    _paint.style = PaintingStyle.stroke;
    _paint.strokeWidth = 2.5;
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x + 1, y + 1, T - 2, T - 2), const Radius.circular(3)),
        _paint);
    _paint.style = PaintingStyle.fill;

    // "?" character
    if (!hit) {
      _tp.text = TextSpan(
        text: '?',
        style: TextStyle(
          color: Colors.white,
          fontSize: T * 0.62,
          fontWeight: FontWeight.w900,
          shadows: const [Shadow(color: Colors.black38, blurRadius: 2, offset: Offset(1, 1))],
        ),
      );
      _tp.layout();
      _tp.paint(canvas, Offset(x + (T - _tp.width) / 2, y + (T - _tp.height) / 2 - 1));
    } else {
      _tp.text = TextSpan(
        text: '■',
        style: TextStyle(color: Colors.grey[600]!, fontSize: T * 0.5),
      );
      _tp.layout();
      _tp.paint(canvas, Offset(x + (T - _tp.width) / 2, y + (T - _tp.height) / 2));
    }

    // Highlight
    _paint.color = Colors.white.withOpacity(0.2);
    canvas.drawRect(Rect.fromLTWH(x + 2, y + 2, T - 4, 5), _paint);
  }

  void _drawHardBlock(Canvas canvas, double x, double y) {
    final T = GameConstants.tileSize;
    _paint.color = const Color(0xFF78909C);
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, T, T), const Radius.circular(2)),
        _paint);
    _paint.color = const Color(0xFF546E7A);
    _paint.style = PaintingStyle.stroke;
    _paint.strokeWidth = 2;
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x + 1, y + 1, T - 2, T - 2), const Radius.circular(2)),
        _paint);
    _paint.style = PaintingStyle.fill;
    _paint.color = Colors.white.withOpacity(0.12);
    canvas.drawRect(Rect.fromLTWH(x + 2, y + 2, T - 4, 4), _paint);
  }

  void _drawPipeBody(Canvas canvas, double x, double y) {
    final T = GameConstants.tileSize;
    // Left half (lighter)
    _paint.color = const Color(GameConstants.pipeLightGreen);
    canvas.drawRect(Rect.fromLTWH(x, y, T * 0.45, T), _paint);
    // Right half (darker)
    _paint.color = const Color(GameConstants.pipeGreen);
    canvas.drawRect(Rect.fromLTWH(x + T * 0.45, y, T * 0.55, T), _paint);
    // Highlight line
    _paint.color = Colors.white.withOpacity(0.2);
    canvas.drawRect(Rect.fromLTWH(x + 4, y, 6, T), _paint);
    // Border
    _paint.color = const Color(0xFF1B5E20);
    _paint.style = PaintingStyle.stroke;
    _paint.strokeWidth = 2;
    canvas.drawRect(Rect.fromLTWH(x, y, T, T), _paint);
    _paint.style = PaintingStyle.fill;
  }

  void _drawPipeTop(Canvas canvas, double x, double y) {
    final T = GameConstants.tileSize;
    final w = T + 8;
    final h = T;
    // Light half
    _paint.color = const Color(GameConstants.pipeLightGreen);
    canvas.drawRRect(
        RRect.fromRectAndCorners(Rect.fromLTWH(x - 4, y, w, h),
            topLeft: const Radius.circular(6), topRight: const Radius.circular(6)),
        _paint);
    // Dark half
    _paint.color = const Color(GameConstants.pipeGreen);
    canvas.drawRRect(
        RRect.fromRectAndCorners(Rect.fromLTWH(x + w * 0.4, y, w * 0.6, h),
            topRight: const Radius.circular(6)),
        _paint);
    // Highlight
    _paint.color = Colors.white.withOpacity(0.22);
    canvas.drawRect(Rect.fromLTWH(x, y + 3, 8, h - 6), _paint);
    // Border
    _paint.color = const Color(0xFF1B5E20);
    _paint.style = PaintingStyle.stroke;
    _paint.strokeWidth = 2.5;
    canvas.drawRRect(
        RRect.fromRectAndCorners(Rect.fromLTWH(x - 4, y, w, h),
            topLeft: const Radius.circular(6), topRight: const Radius.circular(6)),
        _paint);
    _paint.style = PaintingStyle.fill;
  }

  // ── Draw Coins ────────────────────────────────────────────────────────────────
  void _drawCoins(Canvas canvas, double cx) {
    for (final coin in engine.coinObjects) {
      if (coin.collected && !coin.isFloating) continue;
      final x = coin.x - cx;
      final y = coin.y;
      if (x < -40 || x > engine.screenWidth + 40) continue;
      _drawCoin(canvas, x, y, coin.animFrame);
    }
  }

  void _drawCoin(Canvas canvas, double x, double y, int frame) {
    final frames = [1.0, 0.6, 0.15, 0.6];
    final scaleX = frames[frame % 4];
    final cx = x + 14;
    final cy = y + 14;

    canvas.save();
    canvas.translate(cx, cy);
    canvas.scale(scaleX, 1.0);
    canvas.translate(-14, -14);

    // Shadow
    _paint.color = Colors.black.withOpacity(0.15);
    canvas.drawOval(Rect.fromLTWH(2, 2, 24, 24), _paint);

    // Coin body
    final gradient = RadialGradient(
      center: const Alignment(-0.3, -0.3),
      radius: 0.8,
      colors: [
        const Color(0xFFFFEE58),
        const Color(GameConstants.coinYellow),
        const Color(0xFFFF8F00),
      ],
    );
    _paint.shader = gradient.createShader(Rect.fromLTWH(0, 0, 28, 28));
    canvas.drawCircle(const Offset(14, 14), 13, _paint);
    _paint.shader = null;

    // Dollar sign
    _tp.text = const TextSpan(
      text: '₿',
      style: TextStyle(color: Color(0xFFFF8F00), fontSize: 12, fontWeight: FontWeight.bold),
    );
    _tp.layout();
    _tp.paint(canvas, Offset((28 - _tp.width) / 2, (28 - _tp.height) / 2));

    // Shine
    _paint.color = Colors.white.withOpacity(0.4);
    canvas.drawOval(Rect.fromLTWH(5, 4, 8, 5), _paint);

    canvas.restore();
  }

  // ── Draw Player ───────────────────────────────────────────────────────────────
  void _drawPlayer(Canvas canvas, double cx, Size size) {
    final player = engine.player;
    final x = player.x - cx;
    final y = player.y;

    if (player.isDead) {
      _drawMarioSprite(canvas, x, y, player, dead: true);
      return;
    }

    if (player.isInvincible && (tick ~/ 4) % 2 == 0) return;

    _drawMarioSprite(canvas, x, y, player);
  }

  void _drawMarioSprite(Canvas canvas, double x, double y, Player player, {bool dead = false}) {
    final w = player.width;
    final h = player.height;
    final big = player.isBig;

    canvas.save();
    if (!player.facingRight && !dead) {
      canvas.translate(x + w, y);
      canvas.scale(-1, 1);
    } else {
      canvas.translate(x, y);
    }

    if (dead) {
      // Dead Mario flips
      canvas.translate(w / 2, h / 2);
      canvas.scale(1, -1);
      canvas.translate(-w / 2, -h / 2);
    }

    // Hat (red)
    _paint.color = const Color(GameConstants.marioRed);
    final hatW = w * 0.9;
    final hatH = h * 0.22;
    canvas.drawRRect(
        RRect.fromRectAndCorners(Rect.fromLTWH(w * 0.05, 0, hatW, hatH),
            topLeft: const Radius.circular(8), topRight: const Radius.circular(8)),
        _paint);
    // Hat brim
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(-2, hatH - 2, w + 4, 5), const Radius.circular(2)),
        _paint);

    // Face (skin)
    _paint.color = const Color(GameConstants.marioSkin);
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.1, hatH - 1, w * 0.8, h * 0.28), const Radius.circular(5)),
        _paint);

    // Eyes
    _paint.color = Colors.black;
    canvas.drawCircle(Offset(w * 0.55, hatH + h * 0.1), 3.5, _paint);
    _paint.color = Colors.white;
    canvas.drawCircle(Offset(w * 0.55 - 1, hatH + h * 0.1 - 1), 1.5, _paint);

    // Mustache
    _paint.color = const Color(GameConstants.marioBrown);
    final musPath = Path();
    musPath.moveTo(w * 0.2, hatH + h * 0.2);
    musPath.quadraticBezierTo(w * 0.35, hatH + h * 0.25, w * 0.5, hatH + h * 0.2);
    musPath.quadraticBezierTo(w * 0.65, hatH + h * 0.15, w * 0.8, hatH + h * 0.2);
    _paint.style = PaintingStyle.stroke;
    _paint.strokeWidth = 3;
    canvas.drawPath(musPath, _paint);
    _paint.style = PaintingStyle.fill;

    // Body (overalls - blue)
    final bodyY = hatH + h * 0.26;
    final bodyH = h * 0.38;
    _paint.color = const Color(0xFF1565C0);
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.08, bodyY, w * 0.84, bodyH), const Radius.circular(4)),
        _paint);
    // Shirt (red)
    _paint.color = const Color(GameConstants.marioRed);
    canvas.drawRect(Rect.fromLTWH(w * 0.05, bodyY + 2, w * 0.18, bodyH - 4), _paint);
    canvas.drawRect(Rect.fromLTWH(w * 0.77, bodyY + 2, w * 0.18, bodyH - 4), _paint);
    // Overalls buttons
    _paint.color = Colors.yellow;
    canvas.drawCircle(Offset(w * 0.35, bodyY + bodyH * 0.4), 3, _paint);
    canvas.drawCircle(Offset(w * 0.65, bodyY + bodyH * 0.4), 3, _paint);

    // Legs
    final legY = bodyY + bodyH;
    final legH = h * 0.24;
    // Running animation
    final runOffset = player.isRunning && !dead
        ? sin(player.animFrame * pi / 2) * 4.0
        : 0.0;
    _paint.color = const Color(0xFF1565C0);
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.08, legY + runOffset, w * 0.36, legH), const Radius.circular(3)),
        _paint);
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.56, legY - runOffset, w * 0.36, legH), const Radius.circular(3)),
        _paint);

    // Shoes (brown)
    _paint.color = const Color(GameConstants.marioBrown);
    canvas.drawRRect(
        RRect.fromRectAndCorners(Rect.fromLTWH(w * 0.02, legY + legH + runOffset - 2, w * 0.45, h * 0.12),
            bottomLeft: const Radius.circular(4), bottomRight: const Radius.circular(6)),
        _paint);
    canvas.drawRRect(
        RRect.fromRectAndCorners(Rect.fromLTWH(w * 0.53, legY + legH - runOffset - 2, w * 0.45, h * 0.12),
            bottomLeft: const Radius.circular(4), bottomRight: const Radius.circular(6)),
        _paint);

    canvas.restore();
  }

  // ── Draw Enemies ──────────────────────────────────────────────────────────────
  void _drawEnemies(Canvas canvas, double cx) {
    for (final enemy in engine.enemies) {
      if (!enemy.active) continue;
      final x = enemy.x - cx;
      final y = enemy.y;
      if (x < -80 || x > engine.screenWidth + 80) continue;

      if (enemy.type == EnemyType.goomba) {
        _drawGoomba(canvas, x, y, enemy);
      } else {
        _drawKoopa(canvas, x, y, enemy);
      }
    }
  }

  void _drawGoomba(Canvas canvas, double x, double y, Enemy enemy) {
    if (enemy.state == EnemyState.dead) {
      // Squished goomba
      _paint.color = const Color(0xFF5D4037);
      canvas.drawOval(Rect.fromLTWH(x, y + enemy.height - 10, enemy.width, 10), _paint);
      return;
    }

    final w = enemy.width;
    final h = enemy.height;

    canvas.save();
    canvas.translate(x, y);

    // Body
    _paint.color = const Color(0xFF8B4513);
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(0, h * 0.25, w, h * 0.75), const Radius.circular(8)),
        _paint);

    // Head
    _paint.color = const Color(0xFFA0522D);
    canvas.drawOval(Rect.fromLTWH(2, 0, w - 4, h * 0.55), _paint);

    // Eyes
    _paint.color = Colors.white;
    canvas.drawCircle(Offset(w * 0.28, h * 0.2), 7, _paint);
    canvas.drawCircle(Offset(w * 0.72, h * 0.2), 7, _paint);
    _paint.color = Colors.black;
    canvas.drawCircle(Offset(w * 0.3, h * 0.22), 4, _paint);
    canvas.drawCircle(Offset(w * 0.7, h * 0.22), 4, _paint);
    // Angry eyebrows
    _paint.color = Colors.black;
    _paint.strokeWidth = 2.5;
    _paint.style = PaintingStyle.stroke;
    canvas.drawLine(Offset(w * 0.16, h * 0.1), Offset(w * 0.4, h * 0.15), _paint);
    canvas.drawLine(Offset(w * 0.84, h * 0.1), Offset(w * 0.6, h * 0.15), _paint);
    _paint.style = PaintingStyle.fill;

    // Feet (walking animation)
    final footOffset = enemy.animFrame == 0 ? 2.0 : -2.0;
    _paint.color = const Color(0xFF5D4037);
    canvas.drawOval(Rect.fromLTWH(-4, h - 10 + footOffset, w * 0.45, 10), _paint);
    canvas.drawOval(Rect.fromLTWH(w * 0.55, h - 10 - footOffset, w * 0.45 + 4, 10), _paint);

    canvas.restore();
  }

  void _drawKoopa(Canvas canvas, double x, double y, Enemy enemy) {
    final w = enemy.width;
    final h = enemy.height;
    final isShell = enemy.state == EnemyState.shell || enemy.state == EnemyState.shellMoving;

    canvas.save();
    canvas.translate(x, y);

    if (isShell) {
      // Shell
      _paint.color = const Color(GameConstants.koopaGreen);
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(4, 4, w - 8, h - 8), const Radius.circular(16)),
          _paint);
      // Shell pattern
      _paint.color = const Color(0xFF1B5E20);
      _paint.style = PaintingStyle.stroke;
      _paint.strokeWidth = 2;
      canvas.drawOval(Rect.fromLTWH(8, 8, w - 16, h - 16), _paint);
      for (int i = 0; i < 3; i++) {
        canvas.drawLine(Offset(w / 2, 8), Offset(w / 2 + (i - 1) * 10.0, h - 8), _paint);
      }
      _paint.style = PaintingStyle.fill;
      _paint.color = Colors.white.withOpacity(0.3);
      canvas.drawOval(Rect.fromLTWH(8, 8, 12, 9), _paint);
    } else {
      // Shell body
      _paint.color = const Color(0xFF1B5E20);
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(2, h * 0.3, w - 4, h * 0.7), const Radius.circular(6)),
          _paint);
      _paint.color = const Color(GameConstants.koopaGreen);
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(4, h * 0.28, w - 8, h * 0.68), const Radius.circular(5)),
          _paint);

      // Neck + head
      _paint.color = const Color(0xFFCDDC39);
      canvas.drawOval(Rect.fromLTWH(w * 0.2, 0, w * 0.6, h * 0.4), _paint);

      // Eyes
      _paint.color = Colors.white;
      canvas.drawCircle(Offset(w * 0.35, h * 0.16), 5, _paint);
      canvas.drawCircle(Offset(w * 0.65, h * 0.16), 5, _paint);
      _paint.color = Colors.black;
      canvas.drawCircle(Offset(w * 0.36, h * 0.17), 3, _paint);
      canvas.drawCircle(Offset(w * 0.64, h * 0.17), 3, _paint);

      // Feet
      final footOffset = enemy.animFrame == 0 ? 2.0 : -2.0;
      _paint.color = const Color(0xFF827717);
      canvas.drawOval(Rect.fromLTWH(-2, h - 10 + footOffset, w * 0.4, 10), _paint);
      canvas.drawOval(Rect.fromLTWH(w * 0.6, h - 10 - footOffset, w * 0.4 + 2, 10), _paint);
    }

    canvas.restore();
  }

  // ── Draw Power-Ups ────────────────────────────────────────────────────────────
  void _drawPowerUps(Canvas canvas, double cx) {
    for (final pu in engine.powerUps) {
      if (!pu.active) continue;
      final x = pu.x - cx;
      final y = pu.y;
      _drawMushroom(canvas, x, y);
    }
  }

  void _drawMushroom(Canvas canvas, double x, double y) {
    // Cap
    _paint.color = const Color(GameConstants.mushroomRed);
    canvas.drawCircle(Offset(x + 18, y + 14), 18, _paint);
    // White spots
    _paint.color = const Color(GameConstants.mushroomWhite);
    canvas.drawCircle(Offset(x + 10, y + 10), 5, _paint);
    canvas.drawCircle(Offset(x + 26, y + 9), 5, _paint);
    canvas.drawCircle(Offset(x + 18, y + 20), 4, _paint);
    // Stem
    _paint.color = const Color(0xFFF5F5DC);
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x + 8, y + 22, 20, 14), const Radius.circular(4)),
        _paint);
    // Stem highlight
    _paint.color = Colors.white.withOpacity(0.3);
    canvas.drawRect(Rect.fromLTWH(x + 10, y + 24, 6, 10), _paint);
  }

  // ── Draw Flag ──────────────────────────────────────────────────────────────────
  void _drawFlag(Canvas canvas, double cx, Size size) {
    final flag = engine.flag;
    final x = flag.x - cx;
    final poleH = flag.poleHeight * GameConstants.tileSize;
    final poleY = flag.y;

    if (x < -60 || x > size.width + 60) return;

    // Pole
    _paint.color = const Color(GameConstants.flagPole);
    canvas.drawRect(Rect.fromLTWH(x + 20, poleY, 6, poleH), _paint);

    // Flag
    final flagY = poleY + 10 + ((tick ~/ 5) % 6) * 1.2;
    final path = Path();
    path.moveTo(x + 26, flagY);
    path.lineTo(x + 60, flagY + 14);
    path.lineTo(x + 26, flagY + 28);
    path.close();
    _paint.color = const Color(GameConstants.flagGreen);
    canvas.drawPath(path, _paint);

    // Ball on top
    _paint.color = Colors.yellow;
    canvas.drawCircle(Offset(x + 23, poleY), 6, _paint);
  }

  // ── Particles ─────────────────────────────────────────────────────────────────
  void _drawParticles(Canvas canvas) {
    for (final p in engine.particles) {
      _paint.color = p.color.withOpacity(p.life / p.maxLife);
      canvas.drawCircle(Offset(p.x, p.y), p.size, _paint);
    }
  }

  // ── Score Popups ──────────────────────────────────────────────────────────────
  void _drawScorePopups(Canvas canvas) {
    for (final sp in engine.scorePopups) {
      _tp.text = TextSpan(
        text: sp.text,
        style: TextStyle(
          color: Colors.yellow.withOpacity(sp.life),
          fontSize: 18,
          fontWeight: FontWeight.w900,
          shadows: const [Shadow(color: Colors.black54, blurRadius: 3, offset: Offset(1, 1))],
        ),
      );
      _tp.layout();
      _tp.paint(canvas, Offset(sp.x - _tp.width / 2, sp.y));
    }
  }

  @override
  bool shouldRepaint(covariant GamePainter oldDelegate) => true;
}
