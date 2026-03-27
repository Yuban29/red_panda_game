import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/constants.dart';
import 'projectile.dart';

enum WeaponType { acornLauncher, bananaShotgun, bambooRifle }

class Weapon {
  final WeaponType type;
  final String name;
  final String emoji;
  final int damage;
  final double fireRate;     // shots per second
  final int maxAmmo;
  final Color projectileColor;
  final double projectileSize;
  int ammo;
  double _cooldown = 0;

  Weapon({
    required this.type,
    required this.name,
    required this.emoji,
    required this.damage,
    required this.fireRate,
    required this.maxAmmo,
    required this.projectileColor,
    required this.projectileSize,
    required this.ammo,
  });

  bool get canFire => _cooldown <= 0 && (ammo > 0 || type == WeaponType.acornLauncher);
  bool get hasInfiniteAmmo => type == WeaponType.acornLauncher;

  void update(double dt) {
    if (_cooldown > 0) _cooldown -= dt;
  }

  List<Projectile> fire(double x, double y, double angle) {
    if (!canFire) return [];
    _cooldown = 1.0 / fireRate;
    if (!hasInfiniteAmmo) ammo--;

    final List<Projectile> projs = [];

    if (type == WeaponType.bananaShotgun) {
      // Spread: 5 pellets
      for (int i = -2; i <= 2; i++) {
        final spreadAngle = angle + i * 0.15;
        projs.add(Projectile(
          x: x, y: y,
          angle: spreadAngle,
          speed: kBananaSpeed + Random().nextDouble() * 40 - 20,
          damage: damage,
          color: projectileColor,
          size: projectileSize,
          isPlayerProjectile: true,
          weaponType: type,
        ));
      }
    } else {
      projs.add(Projectile(
        x: x, y: y,
        angle: angle,
        speed: type == WeaponType.bambooRifle ? kBambooSpeed : kBulletSpeed,
        damage: damage,
        color: projectileColor,
        size: projectileSize,
        isPlayerProjectile: true,
        weaponType: type,
      ));
    }

    return projs;
  }

  static Weapon acornLauncher() => Weapon(
    type: WeaponType.acornLauncher,
    name: 'Lanzador de Bellotas',
    emoji: '🌰',
    damage: 15,
    fireRate: 3.5,
    maxAmmo: -1,
    projectileColor: const Color(0xFF8B5E3C),
    projectileSize: 5.0,
    ammo: -1,
  );

  static Weapon bananaShotgun() => Weapon(
    type: WeaponType.bananaShotgun,
    name: 'Escopeta Banano',
    emoji: '🍌',
    damage: 12,
    fireRate: 1.2,
    maxAmmo: 30,
    projectileColor: kColorBanana,
    projectileSize: 4.5,
    ammo: 30,
  );

  static Weapon bambooRifle() => Weapon(
    type: WeaponType.bambooRifle,
    name: 'Rifle de Bambú',
    emoji: '🎋',
    damage: 35,
    fireRate: 1.8,
    maxAmmo: 20,
    projectileColor: kColorBamboo,
    projectileSize: 7.0,
    ammo: 20,
  );
}
