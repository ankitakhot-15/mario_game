# 🎮 Super Mario Flutter Edition

A complete Mario-style platformer game built entirely in Flutter using custom `CustomPainter` — **no game engines needed!**

---

## 📱 Features

- ✅ **3 Full Levels** with increasing difficulty
- ✅ **Smooth Physics** — gravity, jumping, friction
- ✅ **Enemies** — Goomba & Koopa (with shell mechanics)
- ✅ **Blocks** — Question blocks, Brick blocks, Hard blocks
- ✅ **Power-ups** — Mushroom (grow big), Star (invincibility)
- ✅ **Coins** — Collect for score
- ✅ **Pipes & Flagpole**
- ✅ **Score & High Score saving**
- ✅ **Lives system** (3 lives)
- ✅ **Timer** (400 seconds per level)
- ✅ **Particle effects**
- ✅ **Mobile touch controls**
- ✅ **Pause / Resume**
- ✅ **Beautiful HUD** (score, coins, lives, timer)

---

## 🚀 How to Build & Run

### Prerequisites
- Flutter 3.x (tested on 3.38.3)
- Android Studio or VS Code with Flutter plugin
- Android device or emulator (API 21+)

### Steps

```bash
# 1. Extract the zip file
unzip mario_game.zip
cd mario_game

# 2. Get dependencies
flutter pub get

# 3. Run on connected device
flutter run

# 4. Build release APK
flutter build apk --release
# APK will be at: build/app/outputs/flutter-apk/app-release.apk
```

---

## 🎮 How to Play

| Control | Action |
|---------|--------|
| **⬅ Button** | Move Left |
| **➡ Button** | Move Right |
| **JUMP Button** | Jump (big red button) |
| **⏸ Button** | Pause / Resume |

### Game Rules
- 🟥 **Goomba** — Stomp (jump on top) to defeat. Gives 200 points
- 🟢 **Koopa** — Stomp to turn into shell, kick shell again to slide it
- ❓ **Question Block** — Hit from below for coins or power-ups
- 🧱 **Brick** — Big Mario can break these, small Mario bounces
- 🍄 **Mushroom** — Collect to grow big
- 🪙 **Coin** — 100 points each
- 🚩 **Flag** — Reach the flagpole to complete the level!
- ⏱ **Timer** — Don't let it reach 0!
- ❤️ **Lives** — You have 3 lives. Lose all = Game Over

### Tips
- Jump on **multiple enemies** in a row for combo points
- **Big Mario** can break brick blocks
- Kick a **Koopa shell** into other enemies for bonus
- Run through levels quickly for time bonus
- Collect all coins for extra score

---

## 📁 Project Structure

```
lib/
├── main.dart                    # App entry point
├── game/
│   ├── constants.dart           # All game constants & tile types
│   ├── models.dart              # Player, Enemy, Coin, Block, etc.
│   ├── level_builder.dart       # 3 complete level layouts
│   ├── game_engine.dart         # Physics, collision, game logic
│   └── game_painter.dart        # All rendering (CustomPainter)
└── screens/
    ├── splash_screen.dart       # Loading screen
    ├── menu_screen.dart         # Main menu with high score
    └── game_screen.dart         # Game screen + HUD + controls
```

---

## ⚙️ Customization

### Change player speed
In `lib/game/constants.dart`:
```dart
static const double playerSpeed = 220.0;  // increase for faster
static const double jumpVelocity = -620.0; // more negative = higher jump
static const double gravity = 1800.0;     // increase for heavier feel
```

### Add more levels
In `lib/game/level_builder.dart`, add a new `_buildLevel4()` method and update `buildLevel()` and `GameConstants.totalLevels = 4`.

### Change enemy speed
```dart
static const double goombaMoveSpeed = 80.0; // increase for harder
```

---

## 📦 Dependencies

```yaml
dependencies:
  flutter_screenutil: ^5.9.3   # Responsive sizing
  shared_preferences: ^2.2.3   # High score storage
  google_fonts: ^6.2.1         # Fonts (optional)
```

> **Note**: The game uses Flutter's built-in `CustomPainter` for all rendering — no Flame engine required!

---

Enjoy the game! 🍄⭐🏆
