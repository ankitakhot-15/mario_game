// lib/game/level_builder.dart
import 'package:flutter/material.dart';
import 'models.dart';
import 'constants.dart';

class LevelBuilder {
  static const double T = GameConstants.tileSize;

  static LevelData buildLevel(int levelIndex, double screenHeight) {
    switch (levelIndex) {
      case 0:
        return _buildLevel1(screenHeight);
      case 1:
        return _buildLevel2(screenHeight);
      case 2:
        return _buildLevel3(screenHeight);
      default:
        return _buildLevel1(screenHeight);
    }
  }

  // ── Level 1: Classic World 1-1 style ───────────────────────────────────────
  static LevelData _buildLevel1(double sh) {
    final double groundY = sh - T * 2;
    final blocks = <Block>[];
    final enemies = <Enemy>[];
    final coins = <Coin>[];
    const double lw = T * 80;

    // Ground tiles (full level)
    for (int i = 0; i < 80; i++) {
      if (i < 15 || i > 17) { // gap at 15-17
        blocks.add(Block(x: i * T, y: groundY, type: TileType.ground));
        blocks.add(Block(x: i * T, y: groundY + T, type: TileType.ground));
      }
    }

    // Question blocks row 1
    blocks.add(Block(x: 16 * T, y: groundY - 4 * T, type: TileType.question, hasItem: true));
    blocks.add(Block(x: 21 * T, y: groundY - 4 * T, type: TileType.question, hasItem: true));
    blocks.add(Block(x: 22 * T, y: groundY - 4 * T, type: TileType.brick));
    blocks.add(Block(x: 23 * T, y: groundY - 4 * T, type: TileType.question, hasItem: true));
    blocks.add(Block(x: 24 * T, y: groundY - 4 * T, type: TileType.brick));
    blocks.add(Block(x: 25 * T, y: groundY - 4 * T, type: TileType.question, hasItem: true));

    // Hidden block above question
    blocks.add(Block(x: 22 * T, y: groundY - 8 * T, type: TileType.question, hasItem: true));

    // Brick platforms
    for (int i = 0; i < 4; i++) {
      blocks.add(Block(x: (29 + i) * T, y: groundY - 3 * T, type: TileType.brick));
    }
    for (int i = 0; i < 3; i++) {
      blocks.add(Block(x: (35 + i) * T, y: groundY - 5 * T, type: TileType.brick));
    }
    blocks.add(Block(x: 38 * T, y: groundY - 5 * T, type: TileType.question, hasItem: true));

    // Staircase
    for (int step = 0; step < 5; step++) {
      for (int h = 0; h <= step; h++) {
        blocks.add(Block(
          x: (58 + step) * T,
          y: groundY - h * T,
          type: TileType.hardBlock,
        ));
      }
    }
    for (int step = 0; step < 5; step++) {
      for (int h = 0; h <= step; h++) {
        blocks.add(Block(
          x: (68 + (4 - step)) * T,
          y: groundY - h * T,
          type: TileType.hardBlock,
        ));
      }
    }

    // Pipes
    _addPipe(blocks, 7, groundY, 2);
    _addPipe(blocks, 37, groundY, 3);
    _addPipe(blocks, 46, groundY, 4);
    _addPipe(blocks, 57, groundY, 3);

    // Coins in air
    for (int i = 0; i < 5; i++) {
      coins.add(Coin(x: (10 + i) * T + 12, y: groundY - 3.5 * T));
    }
    for (int i = 0; i < 3; i++) {
      coins.add(Coin(x: (40 + i) * T + 12, y: groundY - 2.5 * T));
    }

    // Enemies
    enemies.add(Enemy(x: 20 * T, y: groundY - 40, type: EnemyType.goomba));
    enemies.add(Enemy(x: 30 * T, y: groundY - 40, type: EnemyType.goomba));
    enemies.add(Enemy(x: 31 * T + T / 2, y: groundY - 40, type: EnemyType.goomba));
    enemies.add(Enemy(x: 44 * T, y: groundY - 40, type: EnemyType.koopa));
    enemies.add(Enemy(x: 50 * T, y: groundY - 40, type: EnemyType.goomba));
    enemies.add(Enemy(x: 64 * T, y: groundY - 40, type: EnemyType.goomba));
    enemies.add(Enemy(x: 65 * T, y: groundY - 40, type: EnemyType.goomba));

    // Flag
    final flag = Flag(x: (74) * T, y: groundY - 10 * T);

    return LevelData(
      name: '1-1',
      worldNumber: 1,
      levelNumber: 1,
      skyColor: const Color(GameConstants.skyBlue),
      blocks: blocks,
      enemies: enemies,
      coins: coins,
      flag: flag,
      levelWidth: lw,
      playerStartX: T * 3,
      playerStartY: groundY - 60,
    );
  }

  // ── Level 2: Harder obstacles ───────────────────────────────────────────────
  static LevelData _buildLevel2(double sh) {
    final double groundY = sh - T * 2;
    final blocks = <Block>[];
    final enemies = <Enemy>[];
    final coins = <Coin>[];
    const double lw = T * 90;

    // Ground with multiple gaps
    for (int i = 0; i < 90; i++) {
      if ((i < 20 || i > 22) &&
          (i < 38 || i > 41) &&
          (i < 55 || i > 58)) {
        blocks.add(Block(x: i * T, y: groundY, type: TileType.ground));
        blocks.add(Block(x: i * T, y: groundY + T, type: TileType.ground));
      }
    }

    // Elevated platforms
    for (int i = 0; i < 5; i++) {
      blocks.add(Block(x: (8 + i) * T, y: groundY - 4 * T, type: TileType.brick));
    }
    for (int i = 0; i < 4; i++) {
      blocks.add(Block(x: (16 + i) * T, y: groundY - 6 * T, type: TileType.brick));
    }
    blocks.add(Block(x: 12 * T, y: groundY - 4 * T, type: TileType.question, hasItem: true));
    blocks.add(Block(x: 18 * T, y: groundY - 6 * T, type: TileType.question, hasItem: true));
    blocks.add(Block(x: 19 * T, y: groundY - 6 * T, type: TileType.question, hasItem: true));

    // Platform over gap 1
    for (int i = 0; i < 3; i++) {
      blocks.add(Block(x: (21 + i) * T, y: groundY - 5 * T, type: TileType.brick));
    }

    // Cloud platforms
    for (int i = 0; i < 6; i++) {
      blocks.add(Block(x: (28 + i) * T, y: groundY - 7 * T, type: TileType.brick));
    }
    blocks.add(Block(x: 31 * T, y: groundY - 7 * T, type: TileType.question, hasItem: true));

    // More brick structures
    for (int step = 0; step < 4; step++) {
      for (int h = 0; h <= step; h++) {
        blocks.add(Block(
          x: (44 + step) * T,
          y: groundY - h * T,
          type: TileType.hardBlock,
        ));
      }
    }
    for (int step = 3; step >= 0; step--) {
      for (int h = 0; h <= step; h++) {
        blocks.add(Block(
          x: (49 + (3 - step)) * T,
          y: groundY - h * T,
          type: TileType.hardBlock,
        ));
      }
    }

    // Lots of question blocks
    for (int i = 0; i < 3; i++) {
      blocks.add(Block(x: (60 + i * 3) * T, y: groundY - 5 * T, type: TileType.question, hasItem: true));
    }
    for (int i = 0; i < 5; i++) {
      blocks.add(Block(x: (65 + i) * T, y: groundY - 3 * T, type: TileType.brick));
    }

    // Big staircase at end
    for (int step = 0; step < 7; step++) {
      for (int h = 0; h <= step; h++) {
        blocks.add(Block(
          x: (76 + step) * T,
          y: groundY - h * T,
          type: TileType.hardBlock,
        ));
      }
    }

    // Pipes
    _addPipe(blocks, 6, groundY, 2);
    _addPipe(blocks, 35, groundY, 4);
    _addPipe(blocks, 62, groundY, 3);

    // Coins
    for (int i = 0; i < 4; i++) {
      coins.add(Coin(x: (9 + i) * T + 12, y: groundY - 6 * T));
    }
    for (int i = 0; i < 5; i++) {
      coins.add(Coin(x: (28 + i) * T + 12, y: groundY - 9 * T));
    }

    // More enemies
    enemies.add(Enemy(x: 14 * T, y: groundY - 40, type: EnemyType.goomba));
    enemies.add(Enemy(x: 15 * T, y: groundY - 40, type: EnemyType.goomba));
    enemies.add(Enemy(x: 25 * T, y: groundY - 40, type: EnemyType.koopa));
    enemies.add(Enemy(x: 33 * T, y: groundY - 40, type: EnemyType.goomba));
    enemies.add(Enemy(x: 42 * T, y: groundY - 40, type: EnemyType.koopa));
    enemies.add(Enemy(x: 43 * T, y: groundY - 40, type: EnemyType.koopa));
    enemies.add(Enemy(x: 53 * T, y: groundY - 40, type: EnemyType.goomba));
    enemies.add(Enemy(x: 54 * T, y: groundY - 40, type: EnemyType.goomba));
    enemies.add(Enemy(x: 68 * T, y: groundY - 40, type: EnemyType.goomba));
    enemies.add(Enemy(x: 72 * T, y: groundY - 40, type: EnemyType.koopa));

    final flag = Flag(x: (84) * T, y: groundY - 10 * T);

    return LevelData(
      name: '1-2',
      worldNumber: 1,
      levelNumber: 2,
      skyColor: const Color(0xFF3949AB),
      blocks: blocks,
      enemies: enemies,
      coins: coins,
      flag: flag,
      levelWidth: lw,
      playerStartX: T * 3,
      playerStartY: groundY - 60,
    );
  }

  // ── Level 3: Expert level ───────────────────────────────────────────────────
  static LevelData _buildLevel3(double sh) {
    final double groundY = sh - T * 2;
    final blocks = <Block>[];
    final enemies = <Enemy>[];
    final coins = <Coin>[];
    const double lw = T * 100;

    // Ground — lots of gaps
    for (int i = 0; i < 100; i++) {
      if ((i < 12 || i > 14) &&
          (i < 26 || i > 29) &&
          (i < 43 || i > 47) &&
          (i < 60 || i > 64) &&
          (i < 75 || i > 79)) {
        blocks.add(Block(x: i * T, y: groundY, type: TileType.ground));
        blocks.add(Block(x: i * T, y: groundY + T, type: TileType.ground));
      }
    }

    // Floating platforms to bridge gaps
    for (int i = 0; i < 3; i++) {
      blocks.add(Block(x: (13 + i) * T, y: groundY - 3 * T, type: TileType.hardBlock));
    }
    for (int i = 0; i < 3; i++) {
      blocks.add(Block(x: (27 + i) * T, y: groundY - 4 * T, type: TileType.hardBlock));
    }
    for (int i = 0; i < 4; i++) {
      blocks.add(Block(x: (44 + i) * T, y: groundY - 5 * T, type: TileType.hardBlock));
    }
    for (int i = 0; i < 4; i++) {
      blocks.add(Block(x: (61 + i) * T, y: groundY - 3 * T, type: TileType.hardBlock));
    }
    for (int i = 0; i < 4; i++) {
      blocks.add(Block(x: (76 + i) * T, y: groundY - 4 * T, type: TileType.hardBlock));
    }

    // Question blocks everywhere
    for (int i = 0; i < 5; i++) {
      blocks.add(Block(x: (8 + i * 4) * T, y: groundY - 5 * T, type: TileType.question, hasItem: true));
    }
    for (int i = 0; i < 4; i++) {
      blocks.add(Block(x: (35 + i * 3) * T, y: groundY - 7 * T, type: TileType.question, hasItem: true));
    }
    // Brick rows
    for (int i = 0; i < 6; i++) {
      blocks.add(Block(x: (20 + i) * T, y: groundY - 4 * T, type: TileType.brick));
    }
    for (int i = 0; i < 8; i++) {
      blocks.add(Block(x: (50 + i) * T, y: groundY - 3 * T, type: TileType.brick));
    }
    for (int i = 0; i < 6; i++) {
      blocks.add(Block(x: (68 + i) * T, y: groundY - 6 * T, type: TileType.brick));
    }

    // Pipes
    _addPipe(blocks, 5, groundY, 3);
    _addPipe(blocks, 19, groundY, 4);
    _addPipe(blocks, 40, groundY, 5);
    _addPipe(blocks, 57, groundY, 3);
    _addPipe(blocks, 72, groundY, 4);

    // Coins trails
    for (int i = 0; i < 6; i++) {
      coins.add(Coin(x: (13 + i) * T + 12, y: groundY - 5 * T));
    }
    for (int i = 0; i < 5; i++) {
      coins.add(Coin(x: (44 + i) * T + 12, y: groundY - 7 * T));
    }
    for (int i = 0; i < 7; i++) {
      coins.add(Coin(x: (68 + i) * T + 12, y: groundY - 8 * T));
    }

    // Final staircase
    for (int step = 0; step < 8; step++) {
      for (int h = 0; h <= step; h++) {
        blocks.add(Block(
          x: (85 + step) * T,
          y: groundY - h * T,
          type: TileType.hardBlock,
        ));
      }
    }

    // Many enemies
    enemies.add(Enemy(x: 9 * T, y: groundY - 40, type: EnemyType.goomba));
    enemies.add(Enemy(x: 10 * T, y: groundY - 40, type: EnemyType.goomba));
    enemies.add(Enemy(x: 16 * T, y: groundY - 40, type: EnemyType.koopa));
    enemies.add(Enemy(x: 22 * T, y: groundY - 40, type: EnemyType.goomba));
    enemies.add(Enemy(x: 23 * T, y: groundY - 40, type: EnemyType.goomba));
    enemies.add(Enemy(x: 32 * T, y: groundY - 40, type: EnemyType.koopa));
    enemies.add(Enemy(x: 33 * T, y: groundY - 40, type: EnemyType.koopa));
    enemies.add(Enemy(x: 38 * T, y: groundY - 40, type: EnemyType.goomba));
    enemies.add(Enemy(x: 52 * T, y: groundY - 40, type: EnemyType.goomba));
    enemies.add(Enemy(x: 53 * T, y: groundY - 40, type: EnemyType.koopa));
    enemies.add(Enemy(x: 62 * T, y: groundY - 40, type: EnemyType.goomba));
    enemies.add(Enemy(x: 66 * T, y: groundY - 40, type: EnemyType.koopa));
    enemies.add(Enemy(x: 72 * T, y: groundY - 40, type: EnemyType.goomba));
    enemies.add(Enemy(x: 73 * T, y: groundY - 40, type: EnemyType.goomba));
    enemies.add(Enemy(x: 80 * T, y: groundY - 40, type: EnemyType.koopa));

    final flag = Flag(x: (94) * T, y: groundY - 10 * T);

    return LevelData(
      name: '1-3',
      worldNumber: 1,
      levelNumber: 3,
      skyColor: const Color(0xFF1A237E),
      blocks: blocks,
      enemies: enemies,
      coins: coins,
      flag: flag,
      levelWidth: lw,
      playerStartX: T * 3,
      playerStartY: groundY - 60,
    );
  }

  static void _addPipe(List<Block> blocks, int col, double groundY, int height) {
    final T = GameConstants.tileSize;
    // Pipe body
    for (int h = 1; h < height; h++) {
      blocks.add(Block(x: col * T, y: groundY - h * T, type: TileType.pipe));
      blocks.add(Block(x: col * T + T, y: groundY - h * T, type: TileType.pipe));
    }
    // Pipe top
    blocks.add(Block(x: col * T - 4, y: groundY - height * T, type: TileType.pipeTop));
    blocks.add(Block(x: col * T + T + 4, y: groundY - height * T, type: TileType.pipeTop));
  }
}
