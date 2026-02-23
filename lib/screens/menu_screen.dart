// lib/screens/menu_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'game_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _bounce;
  int _highScore = 0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _bounce = Tween<double>(begin: 0, end: -12).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    _loadHighScore();
  }

  Future<void> _loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _highScore = prefs.getInt('high_score') ?? 0);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF5C94FC), Color(0xFF3D7CF4)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Background decorations
              ..._buildBackgroundDecorations(context),
              // Main content
              Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      _buildTitle(),
                      const SizedBox(height: 10),
                      _buildMarioPreview(),
                      const SizedBox(height: 30),
                      _buildButtons(context),
                      const SizedBox(height: 20),
                      _buildHighScore(),
                      const SizedBox(height: 20),
                      _buildCredits(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildBackgroundDecorations(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;
    return [
      // Clouds
      Positioned(left: 20, top: h * 0.08, child: _CloudWidget(size: 80)),
      Positioned(right: 10, top: h * 0.05, child: _CloudWidget(size: 60)),
      Positioned(left: w * 0.4, top: h * 0.12, child: _CloudWidget(size: 50)),
      // Ground
      Positioned(
        bottom: 0,
        left: 0,
        right: 0,
        child: Container(
          height: 60,
          color: const Color(0xFF4CAF50),
          child: Row(
            children: List.generate(20, (i) => _GroundBlock(i)),
          ),
        ),
      ),
    ];
  }

  Widget _buildTitle() {
    return Column(
      children: [
        // Nintendo-style badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.red[700],
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Text('NINTENDO PRESENTS', style: TextStyle(
            color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 2,
          )),
        ),
        const SizedBox(height: 10),
        const Text(
          'SUPER MARIO',
          style: TextStyle(
            color: Colors.white,
            fontSize: 42,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            shadows: [
              Shadow(color: Colors.black54, offset: Offset(4, 4), blurRadius: 0),
              Shadow(color: Color(0xFFE53935), offset: Offset(2, 2), blurRadius: 0),
            ],
          ),
        ),
        const Text(
          'FLUTTER EDITION',
          style: TextStyle(
            color: Color(0xFFFFD700),
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: 4,
            shadows: [
              Shadow(color: Colors.black54, offset: Offset(2, 2), blurRadius: 0),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMarioPreview() {
    return AnimatedBuilder(
      animation: _bounce,
      builder: (_, __) => Transform.translate(
        offset: Offset(0, _bounce.value),
        child: Container(
          width: 90,
          height: 100,
          decoration: BoxDecoration(
            color: const Color(0xFFE53935),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const _MarioIcon(),
        ),
      ),
    );
  }

  Widget _buildButtons(BuildContext context) {
    return Column(
      children: [
        _MenuButton(
          text: '▶  PLAY GAME',
          color: const Color(0xFF4CAF50),
          shadowColor: const Color(0xFF2E7D32),
          onTap: () => Navigator.of(context).push(
            PageRouteBuilder(
              pageBuilder: (_, __, ___) => const GameScreen(),
              transitionDuration: const Duration(milliseconds: 400),
              transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
            ),
          ),
        ),
        const SizedBox(height: 14),
        _MenuButton(
          text: '⚙  HOW TO PLAY',
          color: const Color(0xFF2196F3),
          shadowColor: const Color(0xFF1565C0),
          onTap: () => _showHowToPlay(context),
        ),
        const SizedBox(height: 14),
        _MenuButton(
          text: '🏆  HIGH SCORES',
          color: const Color(0xFFFF9800),
          shadowColor: const Color(0xFFE65100),
          onTap: () => _showHighScore(context),
        ),
      ],
    );
  }

  Widget _buildHighScore() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🏆', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 8),
          Text(
            'HIGH SCORE: ${_highScore.toString().padLeft(6, '0')}',
            style: const TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCredits() {
    return const Text(
      '© 2025 Mario Flutter Edition',
      style: TextStyle(color: Colors.white54, fontSize: 11),
    );
  }

  void _showHowToPlay(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: const Color(0xFF1A237E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('HOW TO PLAY', style: TextStyle(
                color: Color(0xFFFFD700),
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              )),
              const SizedBox(height: 20),
              _howToRow('⬅ ➡', 'Move left / right'),
              _howToRow('🟠 RUN', 'Hold to sprint fast'),
              _howToRow('🔴 JUMP', 'Hold longer = jump higher'),
              _howToRow('RUN + JUMP', 'Long gap? Sprint then jump!'),
              _howToRow('⬇ Stomp', 'Kill Goomba / Koopa'),
              _howToRow('❓ Block', 'Punch from below for items'),
              _howToRow('🍄 Mushroom', 'Grow bigger'),
              _howToRow('🪙 Coin', 'Collect for score'),
              _howToRow('🚩 Flag', 'Reach to complete level'),
              const SizedBox(height: 20),
              const Text('TIPS', style: TextStyle(color: Colors.yellow, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('• Hold RUN (🟠) + JUMP (🔴) to leap over long gaps!\n• Hold JUMP longer for a higher jump\n• Stomp enemies by jumping on them\n• Big Mario can break brick blocks\n• Don\'t fall in gaps!\n• Collect all coins for bonus score',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.6),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('GOT IT!', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _howToRow(String key, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            width: 90,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black38,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(key, style: const TextStyle(color: Colors.yellow, fontSize: 13, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
          ),
          const SizedBox(width: 12),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 13)),
        ],
      ),
    );
  }

  void _showHighScore(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: const Color(0xFF1A237E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🏆 HIGH SCORE', style: TextStyle(
                color: Color(0xFFFFD700), fontSize: 22, fontWeight: FontWeight.w900,
              )),
              const SizedBox(height: 20),
              Text(
                _highScore.toString().padLeft(6, '0'),
                style: const TextStyle(
                  color: Colors.white, fontSize: 48, fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                child: const Text('CLOSE'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final String text;
  final Color color;
  final Color shadowColor;
  final VoidCallback onTap;

  const _MenuButton({required this.text, required this.color, required this.shadowColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 240,
        height: 54,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(color: shadowColor, offset: const Offset(0, 5), blurRadius: 0),
          ],
        ),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
              shadows: [Shadow(color: Colors.black38, offset: Offset(1, 1))],
            ),
          ),
        ),
      ),
    );
  }
}

class _MarioIcon extends StatelessWidget {
  const _MarioIcon();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _MarioIconPainter());
  }
}

class _MarioIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    // Hat
    paint.color = const Color(0xFFE53935);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(10, 10, 70, 18), const Radius.circular(8)), paint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(4, 26, 82, 5), const Radius.circular(2)), paint);
    // Face
    paint.color = const Color(0xFFFFCC80);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(15, 29, 60, 24), const Radius.circular(6)), paint);
    // Eyes
    paint.color = Colors.black;
    canvas.drawCircle(const Offset(58, 38), 4, paint);
    paint.color = Colors.white;
    canvas.drawCircle(const Offset(57, 37), 2, paint);
    // Mustache
    paint.color = const Color(0xFF6D4C41);
    paint.strokeWidth = 3.5;
    paint.style = PaintingStyle.stroke;
    final path = Path();
    path.moveTo(18, 47);
    path.quadraticBezierTo(35, 52, 45, 47);
    path.moveTo(45, 47);
    path.quadraticBezierTo(62, 42, 72, 47);
    canvas.drawPath(path, paint);
    paint.style = PaintingStyle.fill;
    // Body
    paint.color = const Color(0xFF1565C0);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(12, 53, 66, 32), const Radius.circular(4)), paint);
    paint.color = const Color(0xFFE53935);
    canvas.drawRect(Rect.fromLTWH(12, 53, 14, 32), paint);
    canvas.drawRect(Rect.fromLTWH(64, 53, 14, 32), paint);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _CloudWidget extends StatelessWidget {
  final double size;
  const _CloudWidget({required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size * 1.2, size * 0.7),
      painter: _CloudPainter(),
    );
  }
}

class _CloudPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.7);
    canvas.drawCircle(Offset(size.width * 0.25, size.height * 0.55), size.height * 0.45, paint);
    canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.45), size.height * 0.55, paint);
    canvas.drawCircle(Offset(size.width * 0.75, size.height * 0.55), size.height * 0.45, paint);
    canvas.drawRect(Rect.fromLTWH(size.width * 0.1, size.height * 0.55, size.width * 0.8, size.height * 0.45), paint);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _GroundBlock extends StatelessWidget {
  final int index;
  const _GroundBlock(this.index);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: index % 2 == 0 ? const Color(0xFF4CAF50) : const Color(0xFF43A047),
          border: Border.all(color: Colors.black.withOpacity(0.1)),
        ),
      ),
    );
  }
}
