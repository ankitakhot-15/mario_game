// lib/game/models.dart
import 'package:flutter/material.dart';
import 'constants.dart';

// ── Rect helper ─────────────────────────────────────────────────────────────
class GameRect {
  double x, y, width, height;
  GameRect(this.x, this.y, this.width, this.height);

  Rect get rect => Rect.fromLTWH(x, y, width, height);

  bool overlaps(GameRect other) {
    return x < other.x + other.width &&
        x + width > other.x &&
        y < other.y + other.height &&
        y + height > other.y;
  }

  double get left => x;
  double get right => x + width;
  double get top => y;
  double get bottom => y + height;
  double get centerX => x + width / 2;
  double get centerY => y + height / 2;
}

// ── Player ──────────────────────────────────────────────────────────────────
class Player {
  double x;
  double y;
  double vx = 0;
  double vy = 0;
  bool onGround = false;
  bool isDead = false;
  bool isBig = false;
  bool isInvincible = false;
  int invincibleTimer = 0;
  bool facingRight = true;
  bool isRunning = false;
  int animFrame = 0;
  int animTimer = 0;
  bool isJumping = false;

  double get width => GameConstants.playerWidth;
  double get height => isBig ? GameConstants.playerHeight * 1.8 : GameConstants.playerHeight;

  Player({required this.x, required this.y});

  GameRect get bounds => GameRect(x, y, width, height);

  void update(double dt) {
    animTimer++;
    if (animTimer % 6 == 0) {
      animFrame = (animFrame + 1) % 4;
    }
    if (invincibleTimer > 0) invincibleTimer--;
    if (invincibleTimer <= 0) isInvincible = false;
  }
}

// ── Enemy ────────────────────────────────────────────────────────────────────
enum EnemyType { goomba, koopa }
enum EnemyState { walking, dead, shell, shellMoving }

class Enemy {
  double x, y;
  double vx;
  double vy = 0;
  bool onGround = false;
  EnemyType type;
  EnemyState state;
  bool active = true;
  int animFrame = 0;
  int animTimer = 0;
  int deathTimer = 0;
  bool facingRight = false;

  Enemy({
    required this.x,
    required this.y,
    required this.type,
    this.state = EnemyState.walking,
  }) : vx = type == EnemyType.goomba
            ? -GameConstants.goombaMoveSpeed
            : -GameConstants.goombaMoveSpeed;

  double get width => 42.0;
  double get height => type == EnemyType.koopa ? 46.0 : 40.0;

  GameRect get bounds => GameRect(x, y, width, height);

  void update(double dt) {
    animTimer++;
    if (animTimer % 8 == 0) {
      animFrame = (animFrame + 1) % 2;
    }
    if (deathTimer > 0) {
      deathTimer--;
      if (deathTimer <= 0) active = false;
    }
  }
}

// ── Coin ─────────────────────────────────────────────────────────────────────
class Coin {
  double x, y;
  bool collected = false;
  int animFrame = 0;
  int animTimer = 0;
  bool isFloating;
  double floatVy = 0;
  double startY;

  Coin({required this.x, required this.y, this.isFloating = false})
      : startY = y,
        floatVy = isFloating ? -300.0 : 0;

  double get width => 28.0;
  double get height => 28.0;
  GameRect get bounds => GameRect(x, y, width, height);

  void update(double dt) {
    animTimer++;
    if (animTimer % 7 == 0) animFrame = (animFrame + 1) % 4;
    if (isFloating) {
      floatVy += GameConstants.gravity * dt;
      y += floatVy * dt;
      if (y > startY) {
        collected = true;
      }
    }
  }
}

// ── Block ─────────────────────────────────────────────────────────────────────
class Block {
  double x, y;
  int type; // TileType
  bool hit = false;
  bool hasItem = false;
  bool itemReleased = false;
  int hitTimer = 0;
  double hitOffset = 0;

  Block({
    required this.x,
    required this.y,
    required this.type,
    this.hasItem = false,
  });

  double get width => GameConstants.tileSize;
  double get height => GameConstants.tileSize;
  GameRect get bounds => GameRect(x, y + hitOffset, width, height);

  void update(double dt) {
    if (hitTimer > 0) {
      hitTimer--;
      hitOffset = hitTimer > 5 ? -8.0 : (hitTimer > 0 ? -hitTimer.toDouble() : 0);
      if (hitTimer <= 0) hitOffset = 0;
    }
  }
}

// ── PowerUp ───────────────────────────────────────────────────────────────────
enum PowerUpType { mushroom, star, flower }

class PowerUp {
  double x, y;
  double vx = 60;
  double vy = 0;
  bool active = true;
  PowerUpType type;
  bool onGround = false;

  PowerUp({required this.x, required this.y, required this.type});

  double get width => 36.0;
  double get height => 36.0;
  GameRect get bounds => GameRect(x, y, width, height);
}

// ── Particle ──────────────────────────────────────────────────────────────────
class Particle {
  double x, y, vx, vy;
  Color color;
  double life;
  double maxLife;
  double size;

  Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.color,
    this.life = 1.0,
    this.size = 6.0,
  }) : maxLife = life;

  bool get isDead => life <= 0;

  void update(double dt) {
    x += vx * dt;
    y += vy * dt;
    vy += 600 * dt;
    life -= dt * 2;
    size *= 0.97;
  }
}

// ── ScorePopup ────────────────────────────────────────────────────────────────
class ScorePopup {
  double x, y, vy;
  String text;
  double life;

  ScorePopup({required this.x, required this.y, required this.text})
      : vy = -80,
        life = 1.0;

  bool get isDead => life <= 0;

  void update(double dt) {
    y += vy * dt;
    life -= dt * 1.5;
  }
}

// ── Flag ───────────────────────────────────────────────────────────────────────
class Flag {
  double x, y;
  bool reached = false;
  int poleHeight;

  Flag({required this.x, required this.y, this.poleHeight = 8});

  GameRect get poleBounds => GameRect(x + 20, y, 8, poleHeight * GameConstants.tileSize);
  GameRect get flagBounds => GameRect(x, y + 10, 40, 28);
}

// ── Level Data ─────────────────────────────────────────────────────────────────
class LevelData {
  final String name;
  final int worldNumber;
  final int levelNumber;
  final Color skyColor;
  final List<Block> blocks;
  final List<Enemy> enemies;
  final List<Coin> coins;
  final Flag flag;
  final double levelWidth;
  final double playerStartX;
  final double playerStartY;

  LevelData({
    required this.name,
    required this.worldNumber,
    required this.levelNumber,
    required this.skyColor,
    required this.blocks,
    required this.enemies,
    required this.coins,
    required this.flag,
    required this.levelWidth,
    required this.playerStartX,
    required this.playerStartY,
  });
}
