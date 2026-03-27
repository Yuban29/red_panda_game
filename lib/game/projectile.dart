import 'dart:math';
import 'package:flutter/material.dart';
import 'weapon.dart';

class Projectile {
  double x, y;
  final double angle;
  double speed;
  final int damage;
  final Color color;
  final double size;
  final bool isPlayerProjectile;
  final WeaponType? weaponType;
  bool active = true;
  double life = 3.0; // seconds before auto-expire

  Projectile({
    required this.x,
    required this.y,
    required this.angle,
    required this.speed,
    required this.damage,
    required this.color,
    required this.size,
    required this.isPlayerProjectile,
    this.weaponType,
  });

  void update(double dt) {
    x += cos(angle) * speed * dt;
    y += sin(angle) * speed * dt;
    life -= dt;
    if (life <= 0) active = false;
  }

  Rect get bounds => Rect.fromCenter(
    center: Offset(x, y),
    width: size * 2,
    height: size * 2,
  );
}
