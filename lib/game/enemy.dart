import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/constants.dart';
import 'projectile.dart';

enum EnemyState { idle, chasing, attacking, dying, dead }
enum EnemyType { foxRaider, wolfGuard, snowLeopard }

abstract class Enemy {
  double x, y;
  int health;
  int maxHealth;
  double speed;
  int damage;
  EnemyState state = EnemyState.idle;
  double angle = 0;
  double attackCooldown = 0;
  double dyingTimer = 0.8;
  bool active = true;
  int scoreValue;

  // Visual flash on hit
  double hitFlash = 0;

  Enemy({
    required this.x,
    required this.y,
    required this.health,
    required this.speed,
    required this.damage,
    required this.scoreValue,
  }) : maxHealth = health;

  void update(double dt, double playerX, double playerY, List<Projectile> projectiles) {
    if (state == EnemyState.dying) {
      dyingTimer -= dt;
      if (dyingTimer <= 0) {
        state = EnemyState.dead;
        active = false;
      }
      return;
    }

    if (hitFlash > 0) hitFlash -= dt;

    final dx = playerX - x;
    final dy = playerY - y;
    final dist = sqrt(dx * dx + dy * dy);
    angle = atan2(dy, dx);

    if (attackCooldown > 0) attackCooldown -= dt;

    updateBehavior(dt, playerX, playerY, dist, projectiles);
  }

  void updateBehavior(double dt, double playerX, double playerY, double dist, List<Projectile> projectiles);

  void takeDamage(int dmg) {
    health -= dmg;
    hitFlash = 0.15;
    if (health <= 0 && state != EnemyState.dying) {
      health = 0;
      state = EnemyState.dying;
    }
  }

  bool get isDying => state == EnemyState.dying;

  Rect get bounds => Rect.fromCenter(
    center: Offset(x, y),
    width: kEnemySize * 2,
    height: kEnemySize * 2,
  );

  Color get baseColor;
  String get label;
  EnemyType get type;
}

// --- FOX RAIDER: Fast, low health, ranged ---
class FoxRaider extends Enemy {
  FoxRaider({required double x, required double y})
      : super(x: x, y: y, health: 30, speed: 110, damage: 10, scoreValue: 100);

  @override
  Color get baseColor => const Color(0xFFD4722B);
  @override
  String get label => 'Zorro Saqueador';
  @override
  EnemyType get type => EnemyType.foxRaider;

  @override
  void updateBehavior(double dt, double px, double py, double dist, List<Projectile> projectiles) {
    if (dist < 350) {
      state = EnemyState.chasing;
      // Keep distance ~150px
      if (dist > 160) {
        x += cos(angle) * speed * dt;
        y += sin(angle) * speed * dt;
      }
      if (dist < 300 && attackCooldown <= 0) {
        attackCooldown = 1.8;
        state = EnemyState.attacking;
        projectiles.add(Projectile(
          x: x, y: y, angle: angle, speed: 200, damage: damage,
          color: const Color(0xFFFF6600), size: 4,
          isPlayerProjectile: false,
        ));
      }
    } else {
      state = EnemyState.idle;
    }
  }
}

// --- WOLF GUARD: Slow, high health, melee ---
class WolfGuard extends Enemy {
  WolfGuard({required double x, required double y})
      : super(x: x, y: y, health: 80, speed: 65, damage: 20, scoreValue: 200);

  @override
  Color get baseColor => const Color(0xFF607080);
  @override
  String get label => 'Lobo Guardián';
  @override
  EnemyType get type => EnemyType.wolfGuard;

  @override
  void updateBehavior(double dt, double px, double py, double dist, List<Projectile> projectiles) {
    if (dist < 400) {
      state = EnemyState.chasing;
      x += cos(angle) * speed * dt;
      y += sin(angle) * speed * dt;
      if (dist < 35 && attackCooldown <= 0) {
        attackCooldown = 1.2;
        state = EnemyState.attacking;
        projectiles.add(Projectile(
          x: x, y: y, angle: angle, speed: 80, damage: damage,
          color: const Color(0xFF8899AA), size: 6,
          isPlayerProjectile: false,
        ));
      }
    } else {
      state = EnemyState.idle;
    }
  }
}

// --- SNOW LEOPARD: Flying, medium health, ranged ---
class SnowLeopard extends Enemy {
  SnowLeopard({required double x, required double y})
      : super(x: x, y: y, health: 50, speed: 90, damage: 15, scoreValue: 300);

  double _floatTimer = 0;

  @override
  Color get baseColor => const Color(0xFFCCDDEE);
  @override
  String get label => 'Leopardo de las Nieves';
  @override
  EnemyType get type => EnemyType.snowLeopard;

  @override
  void updateBehavior(double dt, double px, double py, double dist, List<Projectile> projectiles) {
    _floatTimer += dt;
    // Floating sine-wave movement
    final floatOffset = sin(_floatTimer * 2.5) * 8 * dt;

    if (dist < 450) {
      state = EnemyState.chasing;
      x += cos(angle) * speed * dt;
      y += sin(angle) * speed * dt + floatOffset;

      if (dist < 320 && attackCooldown <= 0) {
        attackCooldown = 2.2;
        state = EnemyState.attacking;
        // Triple shot
        for (int i = -1; i <= 1; i++) {
          projectiles.add(Projectile(
            x: x, y: y, angle: angle + i * 0.2, speed: 230, damage: damage,
            color: const Color(0xFF99CCFF), size: 5,
            isPlayerProjectile: false,
          ));
        }
      }
    } else {
      state = EnemyState.idle;
    }
  }
}
