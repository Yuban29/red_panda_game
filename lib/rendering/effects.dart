import 'dart:math';
import 'package:flutter/material.dart';

class Particle {
  double x, y;
  double vx, vy;
  double life;
  double maxLife;
  Color color;
  double size;

  Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.life,
    required this.color,
    required this.size,
  }) : maxLife = life;

  bool get active => life > 0;

  void update(double dt) {
    x += vx * dt;
    y += vy * dt;
    vx *= 0.92;
    vy *= 0.92;
    life -= dt;
    size *= 0.97;
  }

  double get alpha => (life / maxLife).clamp(0, 1);
}

class EffectsSystem {
  final List<Particle> particles = [];
  final Random _rng = Random();

  void spawnHitEffect(double x, double y, Color color) {
    for (int i = 0; i < 8; i++) {
      final angle = _rng.nextDouble() * pi * 2;
      final speed = 60 + _rng.nextDouble() * 80;
      particles.add(Particle(
        x: x, y: y,
        vx: cos(angle) * speed,
        vy: sin(angle) * speed,
        life: 0.3 + _rng.nextDouble() * 0.2,
        color: color,
        size: 3 + _rng.nextDouble() * 3,
      ));
    }
  }

  void spawnDeathEffect(double x, double y, Color color) {
    for (int i = 0; i < 20; i++) {
      final angle = _rng.nextDouble() * pi * 2;
      final speed = 40 + _rng.nextDouble() * 120;
      particles.add(Particle(
        x: x, y: y,
        vx: cos(angle) * speed,
        vy: sin(angle) * speed,
        life: 0.5 + _rng.nextDouble() * 0.5,
        color: color,
        size: 4 + _rng.nextDouble() * 6,
      ));
    }
  }

  void spawnPickupEffect(double x, double y) {
    for (int i = 0; i < 10; i++) {
      final angle = _rng.nextDouble() * pi * 2;
      final speed = 30 + _rng.nextDouble() * 60;
      particles.add(Particle(
        x: x, y: y,
        vx: cos(angle) * speed,
        vy: sin(angle) * speed - 40,
        life: 0.6,
        color: Colors.yellow,
        size: 4,
      ));
    }
  }

  void update(double dt) {
    for (final p in particles) {
      p.update(dt);
    }
    particles.removeWhere((p) => !p.active);
  }

  void draw(Canvas canvas) {
    for (final p in particles) {
      final paint = Paint()
        ..color = p.color.withOpacity(p.alpha)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(p.x, p.y), p.size, paint);
    }
  }
}
