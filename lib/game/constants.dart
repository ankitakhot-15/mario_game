// lib/game/constants.dart
class GameConstants {
  // World
  static const double gravity = 1600.0;       // slightly lower for floatier jump
  static const double jumpVelocity = -680.0;  // stronger initial jump
  static const double jumpHoldBoost = -400.0; // extra force while holding jump
  static const double playerSpeed = 220.0;
  static const double playerRunSpeed = 370.0;  // speed when RUN is held
  static const double tileSize = 52.0;

  // Enemy speeds
  static const double goombaMoveSpeed = 80.0;
  static const double koopaShellSpeed = 380.0;

  // Player
  static const double playerWidth = 40.0;
  static const double playerHeight = 48.0;
  static const int maxLives = 3;

  // Coin
  static const int coinScore = 100;
  static const int goombaScore = 200;
  static const int koopaScore = 400;
  static const int flagScore = 5000;

  // Colors
  static const int skyBlue = 0xFF5C94FC;
  static const int groundBrown = 0xFF8B4513;
  static const int groundTop = 0xFF4CAF50;
  static const int brickOrange = 0xFFD2691E;
  static const int questionYellow = 0xFFFFD700;
  static const int coinYellow = 0xFFFFD700;
  static const int marioRed = 0xFFE53935;
  static const int marioSkin = 0xFFFFCC80;
  static const int marioBrown = 0xFF6D4C41;
  static const int goombaColor = 0xFF8B4513;
  static const int koopaGreen = 0xFF388E3C;
  static const int pipeGreen = 0xFF2E7D32;
  static const int pipeLightGreen = 0xFF43A047;
  static const int flagPole = 0xFF9E9E9E;
  static const int flagGreen = 0xFF1B5E20;
  static const int cloudWhite = 0xFFECEFF1;
  static const int bushGreen = 0xFF388E3C;
  static const int mushroomRed = 0xFFE53935;
  static const int mushroomWhite = 0xFFFFFFFF;
  static const int starYellow = 0xFFFFEB3B;

  // Levels
  static const int totalLevels = 3;
}

class TileType {
  static const int empty = 0;
  static const int ground = 1;
  static const int brick = 2;
  static const int question = 3;
  static const int pipe = 4;
  static const int pipeTop = 5;
  static const int coin = 6;
  static const int goomba = 7;
  static const int koopa = 8;
  static const int flagPole = 9;
  static const int castle = 10;
  static const int hardBlock = 11;
  static const int mushroom = 12;
  static const int star = 13;
  static const int cloud = 14;
  static const int bush = 15;
}
