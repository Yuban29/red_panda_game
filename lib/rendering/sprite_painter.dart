import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../game/enemy.dart';
import '../game/weapon.dart';

class SpritePainter {
  // Draw Red Panda player
  static void drawPlayer(Canvas canvas, double x, double y, double angle, bool invulnerable, double flash) {
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(angle + pi / 2);

    final opacity = invulnerable ? (DateTime.now().millisecondsSinceEpoch ~/ 100) % 2 == 0 ? 0.4 : 1.0 : 1.0;

    final bodyPaint = Paint()..color = kColorRedPanda.withOpacity(opacity);
    final facePaint = Paint()..color = kColorCream.withOpacity(opacity);
    final darkPaint = Paint()..color = kColorDarkBrown.withOpacity(opacity);
    final nosePaint = Paint()..color = const Color(0xFF1A0A00).withOpacity(opacity);
    final earPaint  = Paint()..color = const Color(0xFF8B2500).withOpacity(opacity);
    final whitePaint = Paint()..color = Colors.white;

    // Body (rounded rect)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 18, height: 22),
        const Radius.circular(6),
      ),
      bodyPaint,
    );

    // Face (lighter front)
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, -4), width: 14, height: 12),
      facePaint,
    );

    // Ears
    canvas.drawCircle(const Offset(-6, -12), 4, earPaint);
    canvas.drawCircle(const Offset(6, -12), 4, earPaint);
    // Inner ear
    canvas.drawCircle(const Offset(-6, -12), 2, facePaint);
    canvas.drawCircle(const Offset(6, -12), 2, facePaint);

    // Eyes
    canvas.drawCircle(const Offset(-4, -5), 2.5, darkPaint);
    canvas.drawCircle(const Offset(4, -5), 2.5, darkPaint);
    // Eye shine
    canvas.drawCircle(const Offset(-3.2, -5.8), 1, whitePaint);
    canvas.drawCircle(const Offset(4.8, -5.8), 1, whitePaint);


    // Nose
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, -1), width: 5, height: 3),
      nosePaint,
    );

    // Tail (behind body)
    final tailPaint = Paint()
      ..color = kColorRedPanda.withOpacity(opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final tailPath = Path();
    tailPath.moveTo(0, 12);
    tailPath.quadraticBezierTo(12, 18, 8, 28);
    canvas.drawPath(tailPath, tailPaint);

    // Tail stripes
    final stripePaint = Paint()
      ..color = kColorDarkBrown.withOpacity(opacity * 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(tailPath, stripePaint);

    canvas.restore();
  }

  // Draw weapon indicator
  static void drawWeaponIndicator(Canvas canvas, double x, double y, double angle, WeaponType weapon) {
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(angle + pi / 2);

    final paint = Paint()..style = PaintingStyle.fill;
    switch (weapon) {
      case WeaponType.acornLauncher:
        paint.color = const Color(0xFF8B5E3C);
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(4, -2, 10, 4), const Radius.circular(2)),
          paint,
        );
        break;
      case WeaponType.bananaShotgun:
        paint.color = kColorBanana;
        final path = Path();
        path.moveTo(4, 0);
        path.quadraticBezierTo(10, -4, 16, 2);
        path.quadraticBezierTo(10, 6, 4, 0);
        canvas.drawPath(path, paint);
        break;
      case WeaponType.bambooRifle:
        paint.color = kColorBamboo;
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(4, -2, 16, 4), const Radius.circular(1)),
          paint,
        );
        // Bamboo node
        paint.color = kColorLeaf;
        canvas.drawRect(Rect.fromLTWH(10, -3, 2, 6), paint);
        break;
    }

    canvas.restore();
  }

  // Draw Fox Raider
  static void drawFoxRaider(Canvas canvas, double x, double y, double angle, double hitFlash, double healthRatio) {
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(angle + pi / 2);

    final Color base = hitFlash > 0 ? Colors.white : const Color(0xFFD4722B);
    final bodyPaint = Paint()..color = base;
    final whitePaint = Paint()..color = hitFlash > 0 ? Colors.white : Colors.white;
    final darkPaint = Paint()..color = hitFlash > 0 ? Colors.white70 : kColorDarkBrown;

    // Body
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 20, height: 24), bodyPaint);
    // Muzzle
    canvas.drawOval(Rect.fromCenter(center: const Offset(0, -7), width: 10, height: 7), whitePaint);
    // Ears (pointy)
    _drawTriangle(canvas, const Offset(-7, -13), 6, darkPaint..color = base);
    _drawTriangle(canvas, const Offset(7, -13), 6, darkPaint..color = base);
    // Eyes
    darkPaint.color = hitFlash > 0 ? Colors.white60 : const Color(0xFF33AA33);
    canvas.drawCircle(const Offset(-4, -5), 2, darkPaint);
    canvas.drawCircle(const Offset(4, -5), 2, darkPaint);
    // Tail tip
    final tailPaint = Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 3;
    canvas.drawLine(const Offset(0, 12), const Offset(5, 20), tailPaint);

    canvas.restore();
    _drawHealthBar(canvas, x, y, healthRatio, 20);
  }

  // Draw Wolf Guard
  static void drawWolfGuard(Canvas canvas, double x, double y, double angle, double hitFlash, double healthRatio) {
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(angle + pi / 2);

    final Color base = hitFlash > 0 ? Colors.white : const Color(0xFF607080);
    final bodyPaint = Paint()..color = base;
    final lightPaint = Paint()..color = hitFlash > 0 ? Colors.white : const Color(0xFFCCDDDD);

    // Big body
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 24, height: 28), const Radius.circular(4)),
      bodyPaint,
    );
    // Chest
    canvas.drawOval(Rect.fromCenter(center: const Offset(0, 2), width: 14, height: 16), lightPaint);
    // Head/muzzle
    canvas.drawOval(Rect.fromCenter(center: const Offset(0, -10), width: 18, height: 14), bodyPaint);
    canvas.drawOval(Rect.fromCenter(center: const Offset(0, -13), width: 9, height: 6), lightPaint);
    // Pointy ears
    _drawTriangle(canvas, const Offset(-9, -20), 7, bodyPaint);
    _drawTriangle(canvas, const Offset(9, -20), 7, bodyPaint);
    // Eyes (red)
    final eyePaint = Paint()..color = hitFlash > 0 ? Colors.white : Colors.red;
    canvas.drawCircle(const Offset(-4, -12), 2.5, eyePaint);
    canvas.drawCircle(const Offset(4, -12), 2.5, eyePaint);

    canvas.restore();
    _drawHealthBar(canvas, x, y, healthRatio, 26);
  }

  // Draw Snow Leopard
  static void drawSnowLeopard(Canvas canvas, double x, double y, double angle, double hitFlash, double healthRatio) {
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(angle + pi / 2);

    final Color base = hitFlash > 0 ? Colors.white : const Color(0xFFCCDDEE);
    final bodyPaint = Paint()..color = base;
    final spotPaint = Paint()..color = hitFlash > 0 ? Colors.white60 : const Color(0xFF889AAA);

    // Body (oval, floating)
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 22, height: 20), bodyPaint);
    // Spots
    canvas.drawCircle(const Offset(-5, 0), 3, spotPaint);
    canvas.drawCircle(const Offset(5, 3), 2.5, spotPaint);
    canvas.drawCircle(const Offset(0, -4), 2, spotPaint);
    // Head
    canvas.drawOval(Rect.fromCenter(center: const Offset(0, -11), width: 14, height: 12), bodyPaint);
    // Round ears
    canvas.drawCircle(const Offset(-6, -18), 4, bodyPaint);
    canvas.drawCircle(const Offset(6, -18), 4, bodyPaint);
    // Spots on ears
    canvas.drawCircle(const Offset(-6, -18), 2, spotPaint);
    canvas.drawCircle(const Offset(6, -18), 2, spotPaint);
    // Eyes (blue glow)
    final eyePaint = Paint()..color = hitFlash > 0 ? Colors.white : const Color(0xFF44AAFF);
    canvas.drawCircle(const Offset(-3, -12), 2.5, eyePaint);
    canvas.drawCircle(const Offset(3, -12), 2.5, eyePaint);
    // Wings / aura
    final auraPaint = Paint()
      ..color = base.withOpacity(0.3)
      ..style = PaintingStyle.fill;
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 34, height: 16), auraPaint);

    canvas.restore();
    _drawHealthBar(canvas, x, y, healthRatio, 22);
  }

  static void _drawHealthBar(Canvas canvas, double x, double y, double ratio, double width) {
    if (ratio >= 1.0) return;
    const h = 4.0;
    final top = y + 18.0;
    final bgPaint = Paint()..color = Colors.black54;
    final hpPaint = Paint()..color = ratio > 0.5 ? Colors.green : ratio > 0.25 ? Colors.orange : Colors.red;
    canvas.drawRect(Rect.fromLTWH(x - width / 2, top, width, h), bgPaint);
    canvas.drawRect(Rect.fromLTWH(x - width / 2, top, width * ratio, h), hpPaint);
  }

  static void _drawTriangle(Canvas canvas, Offset tip, double size, Paint paint) {
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(tip.dx - size / 2, tip.dy + size)
      ..lineTo(tip.dx + size / 2, tip.dy + size)
      ..close();
    canvas.drawPath(path, paint);
  }

  // Draw tile decorations
  static void drawTree(Canvas canvas, double x, double y, double size) {
    // Trunk
    final trunk = Paint()..color = const Color(0xFF6B3A1F);
    canvas.drawRect(Rect.fromCenter(center: Offset(x, y + size * 0.2), width: size * 0.2, height: size * 0.5), trunk);
    // Leaves
    final leaf = Paint()..color = kColorLeaf;
    canvas.drawCircle(Offset(x, y - size * 0.1), size * 0.45, leaf);
    final leaf2 = Paint()..color = kColorBamboo.withOpacity(0.6);
    canvas.drawCircle(Offset(x - size * 0.15, y + size * 0.05), size * 0.3, leaf2);
    canvas.drawCircle(Offset(x + size * 0.15, y + size * 0.05), size * 0.3, leaf2);
  }

  // Draw pickup items
  static void drawPickupHealth(Canvas canvas, double x, double y) {
    final p = Paint()..color = Colors.red;
    canvas.drawRect(Rect.fromCenter(center: Offset(x, y), width: 14, height: 6), p);
    canvas.drawRect(Rect.fromCenter(center: Offset(x, y), width: 6, height: 14), p);
    canvas.drawCircle(Offset(x, y), 10, Paint()..color = Colors.red.withOpacity(0.2));
  }

  static void drawPickupAmmo(Canvas canvas, double x, double y) {
    final p = Paint()..color = const Color(0xFF8B5E3C);
    for (int i = -1; i <= 1; i++) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x + i * 5, y), width: 5, height: 9),
        p,
      );
    }
  }

  static void drawPickupWeapon(Canvas canvas, double x, double y, bool isBanana) {
    if (isBanana) {
      final p = Paint()..color = kColorBanana..style = PaintingStyle.stroke..strokeWidth = 4..strokeCap = StrokeCap.round;
      final path = Path();
      path.moveTo(x - 8, y + 4);
      path.quadraticBezierTo(x, y - 10, x + 8, y + 4);
      canvas.drawPath(path, p);
    } else {
      // Bamboo stick
      final p = Paint()..color = kColorBamboo;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, y), width: 18, height: 6), const Radius.circular(2)),
        p,
      );
      final node = Paint()..color = kColorLeaf;
      canvas.drawRect(Rect.fromCenter(center: Offset(x, y), width: 2, height: 8), node);
    }
  }
}
