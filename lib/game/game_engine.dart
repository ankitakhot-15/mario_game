// lib/game/game_engine.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'models.dart';
import 'constants.dart';
import 'level_builder.dart';
import 'sound_manager.dart';

enum GameState { playing, paused, dead, levelComplete, gameOver, win }

class GameEngine extends ChangeNotifier {
  // ── State ────────────────────────────────────────────────────────────────────
  GameState state = GameState.playing;
  int score = 0;
  int lives = GameConstants.maxLives;
  int coins = 0;
  int currentLevel = 0;
  int timeLeft = 400;
  int _timeCounter = 0;

  // ── Level Objects ─────────────────────────────────────────────────────────────
  late Player player;
  late LevelData levelData;
  List<Block> blocks = [];
  List<Enemy> enemies = [];
  List<Coin> coinObjects = [];
  List<PowerUp> powerUps = [];
  List<Particle> particles = [];
  List<ScorePopup> scorePopups = [];
  late Flag flag;

  // ── Camera ────────────────────────────────────────────────────────────────────
  double cameraX = 0;
  double screenWidth = 0;
  double screenHeight = 0;

  // ── Input ─────────────────────────────────────────────────────────────────────
  bool leftPressed = false;
  bool rightPressed = false;
  bool jumpPressed = false;
  bool runPressed = false;   // ← RUN button (B button)
  bool _jumpConsumed = false;
  int _jumpHoldFrames = 0;          // how many frames jump has been held
  static const int _maxJumpHold = 14; // frames of extra boost

  final SoundManager _sound = SoundManager();

  // ── Timing ────────────────────────────────────────────────────────────────────
  DateTime _lastUpdate = DateTime.now();
  int _deathTimer = 0;
  int _levelCompleteTimer = 0;
  bool _flagReached = false;

  final Random _rng = Random();

  void init(double w, double h) {
    screenWidth = w;
    screenHeight = h;
    _loadLevel(currentLevel);
    _sound.startMusic();
  }

  void _loadLevel(int idx) {
    levelData = LevelBuilder.buildLevel(idx, screenHeight);
    blocks = List.from(levelData.blocks);
    enemies = List.from(levelData.enemies);
    coinObjects = List.from(levelData.coins);
    powerUps = [];
    particles = [];
    scorePopups = [];
    flag = levelData.flag;
    player = Player(x: levelData.playerStartX, y: levelData.playerStartY);
    cameraX = 0;
    timeLeft = 400;
    _timeCounter = 0;
    _deathTimer = 0;
    _levelCompleteTimer = 0;
    _flagReached = false;
    state = GameState.playing;
    _sound.startMusic();
  }

  void restart() {
    score = 0;
    lives = GameConstants.maxLives;
    coins = 0;
    currentLevel = 0;
    _loadLevel(0);
  }

  void nextLevel() {
    currentLevel++;
    if (currentLevel >= GameConstants.totalLevels) {
      state = GameState.win;
    } else {
      _loadLevel(currentLevel);
    }
    notifyListeners();
  }

  // ── Input handlers ────────────────────────────────────────────────────────────
  void setLeft(bool v) { leftPressed = v; }
  void setRight(bool v) { rightPressed = v; }
  void setRun(bool v) { runPressed = v; }
  void setJump(bool v) {
    if (v && !jumpPressed) {
      _jumpConsumed = false;
      _jumpHoldFrames = 0;
    }
    if (!v) _jumpHoldFrames = _maxJumpHold; // stop boost on release
    jumpPressed = v;
  }
  void togglePause() {
    if (state == GameState.playing) {
      state = GameState.paused;
      _sound.pauseMusic();
    } else if (state == GameState.paused) {
      state = GameState.playing;
      _sound.resumeMusic();
    }
    notifyListeners();
  }

  // ── Main Update ───────────────────────────────────────────────────────────────
  void update() {
    final now = DateTime.now();
    double dt = now.difference(_lastUpdate).inMilliseconds / 1000.0;
    _lastUpdate = now;
    dt = dt.clamp(0, 0.05); // cap delta

    if (state != GameState.playing) {
      if (state == GameState.dead) {
        _deathTimer++;
        if (_deathTimer > 90) {
          if (lives <= 0) {
            state = GameState.gameOver;
            _sound.playGameOver();
          } else {
            _loadLevel(currentLevel);
          }
          notifyListeners();
        }
      }
      if (state == GameState.levelComplete) {
        _levelCompleteTimer++;
        if (_levelCompleteTimer > 120) {
          nextLevel();
        }
      }
      return;
    }

    // Update timer
    _timeCounter++;
    if (_timeCounter >= 60) {
      _timeCounter = 0;
      timeLeft = (timeLeft - 1).clamp(0, 400);
      if (timeLeft <= 0) _killPlayer();
    }

    _updatePlayer(dt);
    _updateEnemies(dt);
    _updateCoins(dt);
    _updatePowerUps(dt);
    _updateParticles(dt);
    _updateScorePopups(dt);
    _updateCamera();

    notifyListeners();
  }

  // ── Player Update ─────────────────────────────────────────────────────────────
  void _updatePlayer(double dt) {
    if (player.isDead) {
      player.vy += GameConstants.gravity * dt;
      player.y += player.vy * dt;
      return;
    }

    // Horizontal movement
    player.isRunning = false;
    final speed = runPressed ? GameConstants.playerRunSpeed : GameConstants.playerSpeed;
    if (leftPressed) {
      player.vx = -speed;
      player.facingRight = false;
      player.isRunning = true;
    } else if (rightPressed) {
      player.vx = speed;
      player.facingRight = true;
      player.isRunning = true;
    } else {
      player.vx *= 0.8; // friction
    }

    // Jump — initial impulse
    if (jumpPressed && !_jumpConsumed && player.onGround) {
      player.vy = GameConstants.jumpVelocity;
      player.onGround = false;
      player.isJumping = true;
      _jumpConsumed = true;
      _jumpHoldFrames = 0;
      _sound.playJump();
    }

    // Variable jump height: keep adding upward force while jump is held
    if (jumpPressed && player.isJumping && !player.onGround &&
        _jumpHoldFrames < _maxJumpHold) {
      player.vy += GameConstants.jumpHoldBoost * dt;
      _jumpHoldFrames++;
    }

    // Gravity
    player.vy += GameConstants.gravity * dt;
    player.vy = player.vy.clamp(-800, 800);

    // Move X
    player.x += player.vx * dt;
    player.x = player.x.clamp(0, levelData.levelWidth - player.width);
    player.onGround = false;

    // Block collisions X
    for (final block in blocks) {
      if (_isBlockSolid(block) && player.bounds.overlaps(block.bounds)) {
        if (player.vx > 0) {
          player.x = block.bounds.left - player.width;
        } else if (player.vx < 0) {
          player.x = block.bounds.right;
        }
        player.vx = 0;
      }
    }

    // Move Y
    player.y += player.vy * dt;

    // Block collisions Y
    for (final block in blocks) {
      if (_isBlockSolid(block) && player.bounds.overlaps(block.bounds)) {
        if (player.vy > 0) {
          // Landing on top
          player.y = block.bounds.top - player.height;
          player.vy = 0;
          player.onGround = true;
          player.isJumping = false;
        } else if (player.vy < 0) {
          // Hitting from below
          player.y = block.bounds.bottom;
          player.vy = 0;
          _hitBlock(block);
        }
      }
    }

    player.update(dt);

    // Fall off screen
    if (player.y > screenHeight + 100) {
      _killPlayer();
    }

    // Enemy collisions
    for (final enemy in enemies) {
      if (!enemy.active || enemy.state == EnemyState.dead) continue;
      if (player.bounds.overlaps(enemy.bounds)) {
        // Stomping enemy
        final playerBottom = player.y + player.height;
        final enemyTop = enemy.y;
        if (playerBottom - enemy.height * 0.3 <= enemyTop + 12 && player.vy > 0) {
          _stompEnemy(enemy);
          player.vy = GameConstants.jumpVelocity * 0.6;
        } else if (!player.isInvincible) {
          // Enemy hits player
          if (player.isBig) {
            player.isBig = false;
            player.isInvincible = true;
            player.invincibleTimer = 120;
            _spawnParticles(player.x + player.width / 2, player.y, Colors.red, 8);
          } else {
            _killPlayer();
          }
        }
      }
    }

    // Coin collection
    for (final coin in coinObjects) {
      if (coin.collected || coin.isFloating) continue;
      if (player.bounds.overlaps(coin.bounds)) {
        coin.collected = true;
        coins++;
        _addScore(GameConstants.coinScore, coin.x, coin.y);
        _spawnParticles(coin.x + 14, coin.y + 14,
            const Color(GameConstants.coinYellow), 5);
        _sound.playCoin();
      }
    }
    coinObjects.removeWhere((c) => c.isFloating && c.collected);

    // Power-up collection
    for (final pu in powerUps) {
      if (!pu.active) continue;
      if (player.bounds.overlaps(pu.bounds)) {
        pu.active = false;
        if (pu.type == PowerUpType.mushroom) {
          player.isBig = true;
          _addScore(1000, pu.x, pu.y);
          _sound.playPowerUp();
        } else if (pu.type == PowerUpType.star) {
          player.isInvincible = true;
          player.invincibleTimer = 600;
          _addScore(1000, pu.x, pu.y);
          _sound.playPowerUp();
        }
        _spawnParticles(pu.x + 18, pu.y + 18,
            const Color(GameConstants.starYellow), 10);
      }
    }
    powerUps.removeWhere((p) => !p.active);

    // Flag
    if (!_flagReached && player.bounds.overlaps(flag.poleBounds)) {
      _reachFlag();
    }
  }

  bool _isBlockSolid(Block block) {
    return block.type != TileType.coin &&
        block.type != TileType.cloud &&
        block.type != TileType.bush;
  }

  void _hitBlock(Block block) {
    if (block.type == TileType.brick) {
      if (player.isBig) {
        // Destroy brick
        blocks.remove(block);
        _spawnParticles(block.x + T / 2, block.y + T / 2,
            const Color(GameConstants.brickOrange), 8);
        _addScore(50, block.x, block.y);
        _sound.playBrickBreak();
      } else {
        block.hitTimer = 10;
      }
    } else if (block.type == TileType.question && !block.hit) {
      block.hit = true;
      block.hitTimer = 10;
      if (block.hasItem && !block.itemReleased) {
        block.itemReleased = true;
        _releaseItem(block);
      } else {
        // Floating coin
        final fc = Coin(
          x: block.x + (T - 28) / 2,
          y: block.y - T,
          isFloating: true,
        );
        coinObjects.add(fc);
        coins++;
        _addScore(GameConstants.coinScore, block.x, block.y);
      }
    }
  }

  void _releaseItem(Block block) {
    powerUps.add(PowerUp(
      x: block.x + (T - 36) / 2,
      y: block.y - 40,
      type: PowerUpType.mushroom,
    ));
  }

  void _stompEnemy(Enemy enemy) {
    if (enemy.type == EnemyType.goomba) {
      enemy.state = EnemyState.dead;
      enemy.deathTimer = 30;
      _addScore(GameConstants.goombaScore, enemy.x, enemy.y);
      _spawnParticles(enemy.x + 21, enemy.y + 20,
          const Color(GameConstants.goombaColor), 6);
      _sound.playStomp();
    } else if (enemy.type == EnemyType.koopa) {
      if (enemy.state == EnemyState.walking) {
        enemy.state = EnemyState.shell;
        enemy.vx = 0;
        _addScore(GameConstants.koopaScore, enemy.x, enemy.y);
      } else if (enemy.state == EnemyState.shell) {
        enemy.state = EnemyState.shellMoving;
        enemy.vx = player.facingRight ? GameConstants.koopaShellSpeed : -GameConstants.koopaShellSpeed;
      }
    }
  }

  void _killPlayer() {
    if (player.isDead) return;
    player.isDead = true;
    player.vy = GameConstants.jumpVelocity * 0.9;
    player.vx = 0;
    lives--;
    state = GameState.dead;
    _deathTimer = 0;
    _spawnParticles(player.x + player.width / 2, player.y + player.height / 2,
        const Color(GameConstants.marioRed), 12);
    _sound.stopMusic();
    _sound.playDeath();
  }

  void _reachFlag() {
    _flagReached = true;
    _addScore(GameConstants.flagScore, flag.x, flag.y);
    state = GameState.levelComplete;
    _levelCompleteTimer = 0;
    _spawnParticles(flag.x + 24, flag.y + 20,
        const Color(GameConstants.starYellow), 20);
    _sound.stopMusic();
    _sound.playFlagpole();
  }

  // ── Enemy Update ──────────────────────────────────────────────────────────────
  void _updateEnemies(double dt) {
    for (final enemy in enemies) {
      if (!enemy.active) continue;
      if (enemy.state == EnemyState.dead) {
        enemy.update(dt);
        continue;
      }

      // Gravity
      if (!enemy.onGround) {
        enemy.vy += GameConstants.gravity * dt;
      }

      // Move X
      enemy.x += enemy.vx * dt;
      enemy.onGround = false;

      // Block collision X
      for (final block in blocks) {
        if (!_isBlockSolid(block)) continue;
        if (enemy.bounds.overlaps(block.bounds)) {
          if (enemy.vx > 0) {
            enemy.x = block.bounds.left - enemy.width;
            enemy.vx = -enemy.vx.abs();
            enemy.facingRight = false;
          } else {
            enemy.x = block.bounds.right;
            enemy.vx = enemy.vx.abs();
            enemy.facingRight = true;
          }
        }
      }

      // Move Y
      enemy.y += enemy.vy * dt;

      // Block collision Y
      for (final block in blocks) {
        if (!_isBlockSolid(block)) continue;
        if (enemy.bounds.overlaps(block.bounds)) {
          if (enemy.vy >= 0) {
            enemy.y = block.bounds.top - enemy.height;
            enemy.vy = 0;
            enemy.onGround = true;
          }
        }
      }

      // Fall off
      if (enemy.y > screenHeight + 100) enemy.active = false;

      // Shell kills other enemies
      if (enemy.state == EnemyState.shellMoving) {
        for (final other in enemies) {
          if (other == enemy || !other.active || other.state == EnemyState.dead) continue;
          if (enemy.bounds.overlaps(other.bounds)) {
            other.state = EnemyState.dead;
            other.deathTimer = 30;
            _addScore(GameConstants.goombaScore * 2, other.x, other.y);
          }
        }
      }

      // Reverse at ledge (goomba)
      if (enemy.type == EnemyType.goomba && enemy.onGround) {
        bool ledgeAhead = true;
        final checkX = enemy.vx > 0 ? enemy.x + enemy.width + 2 : enemy.x - 2;
        for (final block in blocks) {
          if (!_isBlockSolid(block)) continue;
          if (checkX >= block.bounds.left &&
              checkX <= block.bounds.right &&
              (enemy.y + enemy.height).abs() - block.bounds.top.abs() < 10) {
            ledgeAhead = false;
            break;
          }
        }
        if (ledgeAhead) enemy.vx = -enemy.vx;
      }

      enemy.update(dt);
    }
    enemies.removeWhere((e) => !e.active);
  }

  // ── Coin update ───────────────────────────────────────────────────────────────
  void _updateCoins(double dt) {
    for (final coin in coinObjects) {
      if (coin.isFloating) coin.update(dt);
      else coin.update(dt);
    }
  }

  // ── PowerUp update ────────────────────────────────────────────────────────────
  void _updatePowerUps(double dt) {
    for (final pu in powerUps) {
      if (!pu.active) continue;
      pu.vy += GameConstants.gravity * dt;
      pu.x += pu.vx * dt;
      pu.y += pu.vy * dt;

      for (final block in blocks) {
        if (!_isBlockSolid(block)) continue;
        if (pu.bounds.overlaps(block.bounds)) {
          if (pu.vy > 0) {
            pu.y = block.bounds.top - pu.height;
            pu.vy = 0;
            pu.onGround = true;
          } else {
            pu.y = block.bounds.bottom;
            pu.vy = 0;
          }
          if (pu.x + pu.width > block.bounds.left && pu.x < block.bounds.right) {
            pu.vx = -pu.vx;
          }
        }
      }

      if (pu.y > screenHeight + 100) pu.active = false;
    }
  }

  void _updateParticles(double dt) {
    for (final p in particles) p.update(dt);
    particles.removeWhere((p) => p.isDead);
  }

  void _updateScorePopups(double dt) {
    for (final sp in scorePopups) sp.update(dt);
    scorePopups.removeWhere((sp) => sp.isDead);
  }

  void _updateCamera() {
    final target = player.x - screenWidth * 0.35;
    cameraX = target.clamp(0, levelData.levelWidth - screenWidth);
  }

  void _addScore(int points, double x, double y) {
    score += points;
    scorePopups.add(ScorePopup(x: x - cameraX, y: y, text: '+$points'));
  }

  void _spawnParticles(double x, double y, Color color, int count) {
    for (int i = 0; i < count; i++) {
      final angle = _rng.nextDouble() * pi * 2;
      final speed = 80 + _rng.nextDouble() * 200;
      particles.add(Particle(
        x: x,
        y: y,
        vx: cos(angle) * speed,
        vy: sin(angle) * speed - 100,
        color: color,
        life: 0.5 + _rng.nextDouble() * 0.5,
        size: 4 + _rng.nextDouble() * 6,
      ));
    }
  }

  static const double T = GameConstants.tileSize;
}
