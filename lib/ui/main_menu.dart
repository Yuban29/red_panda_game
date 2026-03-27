import 'package:flutter/material.dart';
import '../utils/constants.dart';

class MainMenuScreen extends StatefulWidget {
  final VoidCallback onStartGame;

  const MainMenuScreen({super.key, required this.onStartGame});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _pandaBob;
  late Animation<double> _titleGlow;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _pandaBob = Tween(begin: -8.0, end: 8.0).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    _titleGlow = Tween(begin: 0.5, end: 1.0).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0D1F16), Color(0xFF1A3A2E), Color(0xFF0D1F16)],
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),

            // Title
            AnimatedBuilder(
              animation: _titleGlow,
              builder: (_, __) => Stack(
                alignment: Alignment.center,
                children: [
                  // Glow
                  Text(
                    'PANDA ROJO',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                      color: kColorRedPanda.withOpacity(_titleGlow.value * 0.4),
                      shadows: [
                        Shadow(
                            color: kColorRedPanda.withOpacity(_titleGlow.value),
                            blurRadius: 30),
                      ],
                    ),
                  ),
                  Text(
                    'PANDA ROJO',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                      foreground: Paint()
                        ..shader = LinearGradient(
                          colors: [kColorRedPanda, kColorCream, kColorBanana],
                        ).createShader(const Rect.fromLTWH(0, 0, 300, 60)),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 4),
            const Text(
              'AVENTURA SALVAJE',
              style: TextStyle(
                color: kColorBamboo,
                fontSize: 14,
                letterSpacing: 8,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 40),

            // Animated panda emoji
            AnimatedBuilder(
              animation: _pandaBob,
              builder: (_, __) => Transform.translate(
                offset: Offset(0, _pandaBob.value),
                child: const Text('🦊', style: TextStyle(fontSize: 80)),
              ),
            ),

            const SizedBox(height: 8),
            const Text(
              '¡Defiende el bosque!',
              style: TextStyle(color: Colors.white54, fontSize: 14),
            ),

            const SizedBox(height: 50),

            // Start button
            GestureDetector(
              onTap: widget.onStartGame,
              child: AnimatedBuilder(
                animation: _titleGlow,
                builder: (_, __) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [kColorRedPanda, const Color(0xFF8B1A00)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: kColorRedPanda.withOpacity(_titleGlow.value * 0.7),
                        blurRadius: 20,
                        spreadRadius: 4,
                      ),
                    ],
                    border: Border.all(color: kColorCream.withOpacity(0.4), width: 2),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('🎮', style: TextStyle(fontSize: 22)),
                      SizedBox(width: 12),
                      Text(
                        'NUEVO JUEGO',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const Spacer(),

            // Weapon info
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.black38,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white12),
              ),
              child: const Column(
                children: [
                  Text('ARSENAL', style: TextStyle(
                      color: kColorBamboo, fontSize: 12, letterSpacing: 4, fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _WeaponInfo(emoji: '🌰', name: 'Bellotas', desc: 'Infinito'),
                      _WeaponInfo(emoji: '🍌', name: 'Banano', desc: 'Dispersión'),
                      _WeaponInfo(emoji: '🎋', name: 'Bambú', desc: 'Sniper'),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            const Text(
              'Joystick izquierdo · Fuego derecho',
              style: TextStyle(color: Colors.white30, fontSize: 11),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _WeaponInfo extends StatelessWidget {
  final String emoji;
  final String name;
  final String desc;

  const _WeaponInfo({required this.emoji, required this.name, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 28)),
        const SizedBox(height: 4),
        Text(name, style: const TextStyle(color: kColorCream, fontSize: 11, fontWeight: FontWeight.bold)),
        Text(desc, style: const TextStyle(color: Colors.white38, fontSize: 10)),
      ],
    );
  }
}
