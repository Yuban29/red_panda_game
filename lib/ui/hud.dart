import 'package:flutter/material.dart';
import '../game/player.dart';
import '../game/game_engine.dart';
import '../utils/constants.dart';

class HudOverlay extends StatelessWidget {
  final GameEngine engine;

  const HudOverlay({super.key, required this.engine});

  @override
  Widget build(BuildContext context) {
    final player = engine.player;
    final weapon = player.currentWeapon;
    final enemies = engine.enemies.where((e) => e.active).length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        children: [
          // Top row: health + weapon + level
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Health
              _HudPanel(
                child: Row(
                  children: [
                    const Text('❤️', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 6),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${player.health}/${kPlayerMaxHealth}',
                            style: const TextStyle(
                                color: kColorHudText, fontSize: 13, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        _HealthBar(ratio: player.health / kPlayerMaxHealth),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Current weapon + ammo
              _HudPanel(
                child: Row(
                  children: [
                    Text(weapon.emoji, style: const TextStyle(fontSize: 18)),
                    const SizedBox(width: 6),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(weapon.name,
                            style: const TextStyle(color: kColorHudText, fontSize: 10)),
                        Text(
                          weapon.hasInfiniteAmmo ? '∞' : '${weapon.ammo}/${weapon.maxAmmo}',
                          style: const TextStyle(
                              color: kColorHudAccent, fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),
              // Level + score
              _HudPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('NIVEL ${engine.currentLevel}/3',
                        style: const TextStyle(color: kColorHudAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                    Text('${player.score} pts',
                        style: const TextStyle(color: kColorHudText, fontSize: 13, fontWeight: FontWeight.bold)),
                    Text('Enemigos: $enemies',
                        style: TextStyle(
                            color: enemies > 0 ? Colors.orange : Colors.green,
                            fontSize: 10)),
                  ],
                ),
              ),
            ],
          ),

          // Level name
          if (engine.state == GameState.levelComplete)
            Container(
              margin: const EdgeInsets.only(top: 60),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: kColorDarkBrown.withOpacity(0.9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kColorBamboo, width: 2),
              ),
              child: Column(
                children: [
                  const Text('🐼 ¡NIVEL COMPLETADO! 🐼',
                      style: TextStyle(
                          color: kColorBamboo, fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text('Puntuación: ${player.score}',
                      style: const TextStyle(color: kColorCream, fontSize: 16)),
                  const SizedBox(height: 4),
                  const Text('Preparando siguiente nivel...',
                      style: TextStyle(color: Colors.white54, fontSize: 12)),
                ],
              ),
            ),

          // Weapons row (show all unlocked)
          if (player.weapons.length > 1) ...[
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(bottom: 80),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(player.weapons.length, (i) {
                  final w = player.weapons[i];
                  final isActive = i == player.currentWeaponIndex;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isActive ? kColorHudAccent.withOpacity(0.8) : kColorHudBg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                          color: isActive ? kColorCream : Colors.white24, width: 1.5),
                    ),
                    child: Text(w.emoji,
                        style: TextStyle(fontSize: isActive ? 22 : 16)),
                  );
                }),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HudPanel extends StatelessWidget {
  final Widget child;
  const _HudPanel({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: kColorHudBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white12),
      ),
      child: child,
    );
  }
}

class _HealthBar extends StatelessWidget {
  final double ratio;
  const _HealthBar({required this.ratio});

  @override
  Widget build(BuildContext context) {
    final color = ratio > 0.5
        ? Colors.green
        : ratio > 0.25
            ? Colors.orange
            : Colors.red;
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SizedBox(
        width: 80,
        height: 6,
        child: Stack(children: [
          Container(color: Colors.white12),
          FractionallySizedBox(
            widthFactor: ratio.clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
