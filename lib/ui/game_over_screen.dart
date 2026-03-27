import 'package:flutter/material.dart';
import '../game/player.dart';
import '../utils/constants.dart';

class GameOverScreen extends StatefulWidget {
  final Player player;
  final bool isVictory;
  final int level;
  final VoidCallback onRestart;

  const GameOverScreen({
    super.key,
    required this.player,
    required this.isVictory,
    required this.level,
    required this.onRestart,
  });

  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))
      ..forward();
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWin = widget.isVictory;
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.2,
          colors: isWin
              ? [const Color(0xFF1A3A1A), const Color(0xFF0D200D)]
              : [const Color(0xFF3A0D0D), const Color(0xFF1A0000)],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: ScaleTransition(
            scale: _scale,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 32),
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: kColorDarkBrown.withOpacity(0.95),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isWin ? kColorBamboo : kColorRedPanda,
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (isWin ? kColorBamboo : kColorRedPanda).withOpacity(0.4),
                    blurRadius: 40,
                    spreadRadius: 8,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isWin ? '🏆' : '💀',
                    style: const TextStyle(fontSize: 64),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isWin ? '¡VICTORIA!' : 'GAME OVER',
                    style: TextStyle(
                      color: isWin ? kColorBamboo : kColorRedPanda,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                    ),
                  ),
                  if (isWin) ...[
                    const SizedBox(height: 6),
                    const Text(
                      '¡El bosque está a salvo!',
                      style: TextStyle(color: kColorCream, fontSize: 14),
                    ),
                  ] else ...[
                    const SizedBox(height: 6),
                    Text(
                      'Nivel ${widget.level} — El panda ha caído',
                      style: const TextStyle(color: Colors.white54, fontSize: 13),
                    ),
                  ],

                  const SizedBox(height: 24),
                  const Divider(color: Colors.white12),
                  const SizedBox(height: 16),

                  // Stats
                  _StatRow(icon: '⭐', label: 'Puntuación', value: '${widget.player.score}'),
                  const SizedBox(height: 8),
                  _StatRow(icon: '🦊', label: 'Enemigos eliminados', value: '${widget.player.kills}'),
                  const SizedBox(height: 8),
                  _StatRow(
                    icon: '❤️',
                    label: 'Salud final',
                    value: '${widget.player.health}/${kPlayerMaxHealth}',
                  ),

                  const SizedBox(height: 28),

                  // Restart button
                  GestureDetector(
                    onTap: widget.onRestart,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isWin
                              ? [kColorBamboo, kColorLeaf]
                              : [kColorRedPanda, const Color(0xFF8B1A00)],
                        ),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: (isWin ? kColorBamboo : kColorRedPanda).withOpacity(0.4),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('🔄', style: TextStyle(fontSize: 20)),
                          SizedBox(width: 10),
                          Text(
                            'JUGAR DE NUEVO',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String icon;
  final String label;
  final String value;

  const _StatRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(icon, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 10),
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 13)),
        const Spacer(),
        Text(value,
            style: const TextStyle(
                color: kColorCream, fontSize: 15, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
