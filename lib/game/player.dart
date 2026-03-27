import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/constants.dart';
import 'weapon.dart';
import 'projectile.dart';

class Player {
  double x, y;
  double angle = 0.0;
  int health = kPlayerMaxHealth;
  int score = 0;
  int kills = 0;
  bool alive = true;

  // Invulnerability after taking damage
  double invulTimer = 0.0;
  bool get invulnerable => invulTimer > 0;
  double damageFlash = 0.0;

  // Weapons
  final List<Weapon> weapons = [
    Weapon.acornLauncher(),
  ];
  int currentWeaponIndex = 0;
  Weapon get currentWeapon => weapons[currentWeaponIndex];

  Player({required this.x, required this.y});

  void update(double dt, double dx, double dy) {
    // Movement + angle
    if (dx != 0 || dy != 0) {
      angle = atan2(dy, dx);
    }
    x += dx * kPlayerSpeed * dt;
    y += dy * kPlayerSpeed * dt;

    // Timers
    if (invulTimer > 0) invulTimer -= dt;
    if (damageFlash > 0) damageFlash -= dt;
    currentWeapon.update(dt);
  }

  List<Projectile> tryFire() {
    final projs = currentWeapon.fire(x, y, angle);
    return projs;
  }

  void takeDamage(int dmg) {
    if (invulnerable) return;
    health -= dmg;
    invulTimer = 1.0;
    damageFlash = 0.3;
    if (health <= 0) {
      health = 0;
      alive = false;
    }
  }

  void heal(int amount) {
    health = min(kPlayerMaxHealth, health + amount);
  }

  void addWeapon(Weapon w) {
    // Check if already have this weapon type, if so add ammo
    for (final existing in weapons) {
      if (existing.type == w.type) {
        existing.ammo = min(existing.maxAmmo, existing.ammo + w.ammo);
        return;
      }
    }
    weapons.add(w);
  }

  void nextWeapon() {
    currentWeaponIndex = (currentWeaponIndex + 1) % weapons.length;
  }

  Rect get bounds => Rect.fromCenter(
    center: Offset(x, y),
    width: kPlayerSize * 2,
    height: kPlayerSize * 2,
  );
}
