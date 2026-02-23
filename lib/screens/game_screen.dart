// lib/screens/game_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../game/game_engine.dart';
import '../game/game_painter.dart';
import '../game/sound_manager.dart';
import 'menu_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late GameEngine _engine;
  Timer? _gameLoop;
  int _tick = 0;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _engine = GameEngine();
  }

  void _startGame(double w, double h) {
    if (_initialized) return;
    _initialized = true;
    _engine.init(w, h);
    _gameLoop = Timer.periodic(const Duration(milliseconds: 16), (_) {
      _engine.update();
      _tick++;
      if (mounted) setState(() {});
      _checkGameEvents();
    });
  }

  void _checkGameEvents() async {
    if (_engine.state == GameState.gameOver || _engine.state == GameState.win) {
      _gameLoop?.cancel();
      // Save high score
      final prefs = await SharedPreferences.getInstance();
      final prev = prefs.getInt('high_score') ?? 0;
      if (_engine.score > prev) {
        await prefs.setInt('high_score', _engine.score);
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      if (_engine.state == GameState.playing) {
        _engine.togglePause();
      }
    }
  }

  @override
  void dispose() {
    _gameLoop?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          _startGame(w, h);

          return Stack(
            children: [
              // Game canvas
              CustomPaint(
                painter: GamePainter(_engine, _tick),
                size: Size(w, h),
              ),

              // HUD
              _buildHUD(),

              // Overlays
              if (_engine.state == GameState.paused) _buildPauseOverlay(),
              if (_engine.state == GameState.dead) _buildDeadOverlay(),
              if (_engine.state == GameState.gameOver) _buildGameOverOverlay(),
              if (_engine.state == GameState.levelComplete) _buildLevelCompleteOverlay(),
              if (_engine.state == GameState.win) _buildWinOverlay(),

              // Controls
              _buildControls(h),
            ],
          );
        },
      ),
    );
  }

  // ── HUD ───────────────────────────────────────────────────────────────────────
  Widget _buildHUD() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Left - Score & coins
            _HudPanel(children: [
              _HudLabel('MARIO'),
              _HudValue(_engine.score.toString().padLeft(6, '0')),
              const SizedBox(height: 2),
              Row(children: [
                const Text('🪙', style: TextStyle(fontSize: 12)),
                const SizedBox(width: 3),
                _HudValue('×${_engine.coins.toString().padLeft(2, '0')}'),
              ]),
            ]),

            // Center - World & time
            _HudPanel(children: [
              _HudLabel('WORLD'),
              _HudValue(_engine.levelData.name),
              const SizedBox(height: 2),
              Row(children: [
                const Text('⏱', style: TextStyle(fontSize: 10)),
                const SizedBox(width: 2),
                _HudValue(_engine.timeLeft.toString().padLeft(3, '0'),
                    color: _engine.timeLeft < 100 ? Colors.red : Colors.white),
              ]),
            ]),

            // Right - Lives & pause
            Row(
              children: [
                _HudPanel(children: [
                  _HudLabel('LIVES'),
                  Row(
                    children: List.generate(
                      _engine.lives.clamp(0, 3),
                      (_) => const Text('❤️', style: TextStyle(fontSize: 14)),
                    ),
                  ),
                ]),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    SoundManager().toggleSound();
                    setState(() {});
                  },
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      SoundManager().soundEnabled ? Icons.volume_up : Icons.volume_off,
                      color: SoundManager().soundEnabled ? Colors.white : Colors.grey,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: _engine.togglePause,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _engine.state == GameState.paused ? Icons.play_arrow : Icons.pause,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Controls ──────────────────────────────────────────────────────────────────
  Widget _buildControls(double screenHeight) {
    if (_engine.state != GameState.playing && _engine.state != GameState.paused) {
      return const SizedBox.shrink();
    }

    return Positioned(
      bottom: 20,
      left: 0,
      right: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // ── Left side: D-Pad + RUN ──────────────────────────────────
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // RUN button (hold to sprint for long gaps)
                _GameButton(
                  icon: Icons.directions_run,
                  size: 52,
                  color: const Color(0xFFFF6F00),
                  onPressed: () => _engine.setRun(true),
                  onReleased: () => _engine.setRun(false),
                  label: 'RUN',
                ),
                const SizedBox(height: 8),
                // Left / Right arrows
                Row(
                  children: [
                    _GameButton(
                      icon: Icons.arrow_back_ios,
                      onPressed: () => _engine.setLeft(true),
                      onReleased: () => _engine.setLeft(false),
                    ),
                    const SizedBox(width: 10),
                    _GameButton(
                      icon: Icons.arrow_forward_ios,
                      onPressed: () => _engine.setRight(true),
                      onReleased: () => _engine.setRight(false),
                    ),
                  ],
                ),
              ],
            ),

            // ── Right side: JUMP ────────────────────────────────────────
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Tip label
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    '💡 Hold RUN then JUMP\nfor long gaps!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 9, height: 1.3),
                  ),
                ),
                const SizedBox(height: 6),
                _GameButton(
                  icon: Icons.keyboard_arrow_up,
                  size: 72,
                  color: const Color(0xFFE53935),
                  onPressed: () => _engine.setJump(true),
                  onReleased: () => _engine.setJump(false),
                  label: 'JUMP',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Overlays ──────────────────────────────────────────────────────────────────
  Widget _buildPauseOverlay() {
    return _Overlay(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('PAUSED', style: _overlayTitle),
          const SizedBox(height: 30),
          _OverlayButton(text: '▶  RESUME', color: Colors.green, onTap: _engine.togglePause),
          const SizedBox(height: 14),
          _OverlayButton(
            text: '🏠  MENU',
            color: Colors.blueGrey,
            onTap: () {
              _gameLoop?.cancel();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const MenuScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDeadOverlay() {
    return _Overlay(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('😵', style: TextStyle(fontSize: 60)),
          const SizedBox(height: 10),
          const Text('OH NO!', style: _overlayTitle),
          const SizedBox(height: 8),
          Text(
            'Lives: ${_engine.lives}',
            style: const TextStyle(color: Colors.white70, fontSize: 18),
          ),
          const SizedBox(height: 10),
          const Text('Respawning...', style: TextStyle(color: Colors.white54, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildGameOverOverlay() {
    return _Overlay(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('GAME OVER', style: _overlayTitle),
          const SizedBox(height: 10),
          Text(
            'SCORE: ${_engine.score.toString().padLeft(6, '0')}',
            style: const TextStyle(color: Color(0xFFFFD700), fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 30),
          _OverlayButton(
            text: '🔄  TRY AGAIN',
            color: Colors.green,
            onTap: () {
              _engine.restart();
              _initialized = false;
              final sz = MediaQuery.of(context).size;
              _startGame(sz.width, sz.height);
            },
          ),
          const SizedBox(height: 14),
          _OverlayButton(
            text: '🏠  MENU',
            color: Colors.blueGrey,
            onTap: () {
              _gameLoop?.cancel();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const MenuScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLevelCompleteOverlay() {
    return _Overlay(
      opacity: 0.75,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🎉', style: TextStyle(fontSize: 60)),
          const Text('LEVEL COMPLETE!', style: _overlayTitle),
          const SizedBox(height: 8),
          Text(
            'SCORE: ${_engine.score.toString().padLeft(6, '0')}',
            style: const TextStyle(color: Color(0xFFFFD700), fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          const Text('Next level loading...', style: TextStyle(color: Colors.white70, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildWinOverlay() {
    return _Overlay(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🏆', style: TextStyle(fontSize: 72)),
            const Text('YOU WIN!', style: _overlayTitle),
            const SizedBox(height: 8),
            const Text('CONGRATULATIONS!', style: TextStyle(
              color: Color(0xFFFFD700), fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: 2,
            )),
            const SizedBox(height: 12),
            Text('FINAL SCORE: ${_engine.score.toString().padLeft(6, '0')}',
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            Text('COINS: ${_engine.coins}  LIVES: ${_engine.lives}',
              style: const TextStyle(color: Colors.white70, fontSize: 15)),
            const SizedBox(height: 30),
            _OverlayButton(
              text: '🔄  PLAY AGAIN',
              color: Colors.green,
              onTap: () {
                _engine.restart();
                _initialized = false;
                _gameLoop?.cancel();
                _gameLoop = Timer.periodic(const Duration(milliseconds: 16), (_) {
                  _engine.update();
                  _tick++;
                  if (mounted) setState(() {});
                });
              },
            ),
            const SizedBox(height: 14),
            _OverlayButton(
              text: '🏠  MENU',
              color: Colors.blueGrey,
              onTap: () {
                _gameLoop?.cancel();
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const MenuScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  static const _overlayTitle = TextStyle(
    color: Colors.white,
    fontSize: 34,
    fontWeight: FontWeight.w900,
    letterSpacing: 2,
    shadows: [Shadow(color: Colors.black54, offset: Offset(3, 3))],
  );
}

// ── HUD Helpers ───────────────────────────────────────────────────────────────
class _HudPanel extends StatelessWidget {
  final List<Widget> children;
  const _HudPanel({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}

class _HudLabel extends StatelessWidget {
  final String text;
  const _HudLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text, style: const TextStyle(
      color: Colors.white70, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1.5,
    ));
  }
}

class _HudValue extends StatelessWidget {
  final String text;
  final Color color;
  const _HudValue(this.text, {this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return Text(text, style: TextStyle(
      color: color, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1,
    ));
  }
}

// ── Game Controls ─────────────────────────────────────────────────────────────
class _GameButton extends StatefulWidget {
  final IconData icon;
  final double size;
  final Color color;
  final VoidCallback onPressed;
  final VoidCallback onReleased;
  final String? label;

  const _GameButton({
    required this.icon,
    required this.onPressed,
    required this.onReleased,
    this.size = 58,
    this.color = const Color(0xFF37474F),
    this.label,
  });

  @override
  State<_GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<_GameButton> {
  bool _pressed = false;

  void _doPress() {
    if (!_pressed) {
      setState(() => _pressed = true);
      widget.onPressed();
    }
  }

  void _doRelease() {
    if (_pressed) {
      setState(() => _pressed = false);
      widget.onReleased();
    }
  }

  @override
  void dispose() {
    if (_pressed) widget.onReleased();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _doPress(),
      onPointerUp: (_) => _doRelease(),
      onPointerCancel: (_) => _doRelease(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 60),
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          color: _pressed ? widget.color.withOpacity(0.6) : widget.color.withOpacity(0.88),
          shape: BoxShape.circle,
          boxShadow: _pressed ? [] : [
            BoxShadow(
              color: widget.color.withOpacity(0.5),
              offset: const Offset(0, 4),
              blurRadius: 8,
            ),
          ],
          border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(widget.icon, color: Colors.white, size: widget.size * 0.42),
            if (widget.label != null) ...[
              Text(widget.label!,
                style: TextStyle(color: Colors.white, fontSize: widget.size * 0.15, fontWeight: FontWeight.w800),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Overlay widgets ───────────────────────────────────────────────────────────
class _Overlay extends StatelessWidget {
  final Widget child;
  final double opacity;
  const _Overlay({required this.child, this.opacity = 0.88});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(opacity),
      child: Center(child: child),
    );
  }
}

class _OverlayButton extends StatelessWidget {
  final String text;
  final Color color;
  final VoidCallback onTap;

  const _OverlayButton({required this.text, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 220,
        height: 52,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [BoxShadow(color: color.withOpacity(0.5), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Center(
          child: Text(text, style: const TextStyle(
            color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: 1,
          )),
        ),
      ),
    );
  }
}
