import 'dart:math';
import 'package:flutter/material.dart';
import '../game/game_engine.dart';
import '../game/game_map.dart';
import '../game/enemy.dart';
import '../game/pickup.dart';
import '../utils/constants.dart';
import 'sprite_painter.dart';

class GameRenderer extends CustomPainter {
  final GameEngine engine;
  final Size screenSize;

  GameRenderer({required this.engine, required this.screenSize});

  @override
  void paint(Canvas canvas, Size size) {
    final player = engine.player;
    final map = engine.map;

    // Camera: center on player
    final camX = player.x - size.width / 2;
    final camY = player.y - size.height / 2;

    canvas.save();
    canvas.translate(-camX, -camY);

    // --- Background ---
    final bgPaint = Paint()..color = kColorSky;
    canvas.drawRect(
      Rect.fromLTWH(camX, camY, size.width, size.height),
      bgPaint,
    );

    // --- Draw floor pattern ---
    _drawFloor(canvas, map, camX, camY, size);

    // --- Draw tiles ---
    _drawTiles(canvas, map, camX, camY, size);

    // --- Pickups ---
    for (final pu in engine.pickups) {
      if (!pu.active) continue;
      _drawPickup(canvas, pu);
    }

    // --- Projectiles ---
    for (final p in engine.projectiles) {
      if (!p.active) continue;
      final paint = Paint()
        ..color = p.color
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      canvas.drawCircle(Offset(p.x, p.y), p.size, paint);
      // Core
      canvas.drawCircle(Offset(p.x, p.y), p.size * 0.5,
          Paint()..color = Colors.white.withOpacity(0.8));
    }

    // --- Enemies ---
    for (final e in engine.enemies) {
      if (!e.active) continue;
      final healthRatio = e.health / e.maxHealth;
      switch (e.type) {
        case EnemyType.foxRaider:
          SpritePainter.drawFoxRaider(canvas, e.x, e.y, e.angle, e.hitFlash, healthRatio);
          break;
        case EnemyType.wolfGuard:
          SpritePainter.drawWolfGuard(canvas, e.x, e.y, e.angle, e.hitFlash, healthRatio);
          break;
        case EnemyType.snowLeopard:
          SpritePainter.drawSnowLeopard(canvas, e.x, e.y, e.angle, e.hitFlash, healthRatio);
          break;
      }
    }

    // --- Player weapon ---
    SpritePainter.drawWeaponIndicator(
      canvas, player.x, player.y, player.angle, player.currentWeapon.type);

    // --- Player ---
    SpritePainter.drawPlayer(
      canvas, player.x, player.y, player.angle,
      player.invulnerable, player.damageFlash);

    // --- Particles ---
    engine.effects.draw(canvas);

    canvas.restore();

    // --- Damage flash overlay ---
    if (player.damageFlash > 0) {
      final flashPaint = Paint()
        ..color = kColorFlash.withOpacity(
            (player.damageFlash / 0.3).clamp(0, 0.55));
      canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), flashPaint);
    }

    // --- Minimap ---
    _drawMinimap(canvas, size, map, player, engine.enemies);
  }

  void _drawFloor(Canvas canvas, GameMap map, double camX, double camY, Size size) {
    final floorPaint = Paint()..color = kColorLeaf.withOpacity(0.15);
    // Draw subtle grid on floor
    final startCol = max(0, (camX / kTileSize).floor());
    final endCol = min(map.width, ((camX + size.width) / kTileSize).ceil());
    final startRow = max(0, (camY / kTileSize).floor());
    final endRow = min(map.height, ((camY + size.height) / kTileSize).ceil());

    for (int row = startRow; row < endRow; row++) {
      for (int col = startCol; col < endCol; col++) {
        if (!map.isWall(col, row)) {
          final r = Rect.fromLTWH(col * kTileSize, row * kTileSize, kTileSize, kTileSize);
          // Checkerboard subtle
          if ((col + row) % 2 == 0) {
            canvas.drawRect(r, floorPaint);
          }
        }
      }
    }
  }

  void _drawTiles(Canvas canvas, GameMap map, double camX, double camY, Size size) {
    final startCol = max(0, (camX / kTileSize).floor());
    final endCol = min(map.width, ((camX + size.width) / kTileSize).ceil());
    final startRow = max(0, (camY / kTileSize).floor());
    final endRow = min(map.height, ((camY + size.height) / kTileSize).ceil());

    for (int row = startRow; row < endRow; row++) {
      for (int col = startCol; col < endCol; col++) {
        final tile = map.tileAt(col, row);
        final rect = Rect.fromLTWH(col * kTileSize, row * kTileSize, kTileSize, kTileSize);
        final cx = col * kTileSize + kTileSize / 2;
        final cy = row * kTileSize + kTileSize / 2;

        switch (tile) {
          case TileType.wall:
            final p = Paint()..color = kColorDarkBrown;
            canvas.drawRect(rect, p);
            // Top bevel
            final bevel = Paint()..color = const Color(0xFF4A2A10);
            canvas.drawRect(Rect.fromLTWH(col * kTileSize, row * kTileSize, kTileSize, 4), bevel);
            break;
          case TileType.tree:
            SpritePainter.drawTree(canvas, cx, cy, kTileSize);
            break;
          case TileType.door:
            final dp = Paint()..color = const Color(0xFF8B6914);
            canvas.drawRRect(
              RRect.fromRectAndRadius(rect.deflate(3), const Radius.circular(4)),
              dp,
            );
            final hinges = Paint()..color = const Color(0xFFFFCC44);
            canvas.drawCircle(Offset(cx, cy - 8), 3, hinges);
            canvas.drawCircle(Offset(cx, cy + 8), 3, hinges);
            break;
          case TileType.exit:
            final ep = Paint()..color = const Color(0xFF00FF99).withOpacity(0.7);
            canvas.drawRect(rect, ep);
            // Pulsing star
            final starPaint = Paint()..color = Colors.white..style = PaintingStyle.fill;
            _drawStar(canvas, Offset(cx, cy), 12, starPaint);
            final label = TextPainter(
              text: const TextSpan(text: 'EXIT', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
              textDirection: TextDirection.ltr,
            )..layout();
            label.paint(canvas, Offset(cx - label.width / 2, cy + 16));
            break;
          default:
            break;
        }
      }
    }
  }

  void _drawStar(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    for (int i = 0; i < 5; i++) {
      final outerAngle = (i * 4 * pi / 5) - pi / 2;
      final innerAngle = outerAngle + 2 * pi / 10;
      final outer = Offset(center.dx + cos(outerAngle) * radius, center.dy + sin(outerAngle) * radius);
      final inner = Offset(center.dx + cos(innerAngle) * radius * 0.4, center.dy + sin(innerAngle) * radius * 0.4);
      if (i == 0) path.moveTo(outer.dx, outer.dy);
      else path.lineTo(outer.dx, outer.dy);
      path.lineTo(inner.dx, inner.dy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawPickup(Canvas canvas, Pickup pu) {
    final y = pu.y + pu.bobOffset;
    // Glow
    canvas.drawCircle(
      Offset(pu.x, y),
      18,
      Paint()..color = pu.color.withOpacity(0.2)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    switch (pu.type) {
      case PickupType.health:
        SpritePainter.drawPickupHealth(canvas, pu.x, y);
        break;
      case PickupType.ammo:
        SpritePainter.drawPickupAmmo(canvas, pu.x, y);
        break;
      case PickupType.bananaShotgun:
        SpritePainter.drawPickupWeapon(canvas, pu.x, y, true);
        break;
      case PickupType.bambooRifle:
        SpritePainter.drawPickupWeapon(canvas, pu.x, y, false);
        break;
    }
  }

  void _drawMinimap(Canvas canvas, Size size, GameMap map, player, enemies) {
    const mmW = 100.0;
    const mmH = 65.0;
    const mmX = 8.0;
    final mmY = size.height - mmH - 8;
    const scaleX = mmW / (kMapWidth * kTileSize);
    const scaleY = mmH / (kMapHeight * kTileSize);

    // BG
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(mmX - 2, mmY - 2, mmW + 4, mmH + 4), const Radius.circular(4)),
      Paint()..color = Colors.black54,
    );

    // Tiles
    for (int row = 0; row < map.height; row++) {
      for (int col = 0; col < map.width; col++) {
        final tile = map.tileAt(col, row);
        Color c;
        if (tile == TileType.wall || tile == TileType.tree) {
          c = kColorDarkBrown;
        } else if (tile == TileType.exit) {
          c = const Color(0xFF00FF99);
        } else {
          c = kColorLeaf.withOpacity(0.4);
        }
        canvas.drawRect(
          Rect.fromLTWH(mmX + col * scaleX * kTileSize, mmY + row * scaleY * kTileSize,
              scaleX * kTileSize + 0.5, scaleY * kTileSize + 0.5),
          Paint()..color = c,
        );
      }
    }

    // Enemies on minimap
    for (final e in enemies) {
      canvas.drawCircle(
        Offset(mmX + e.x * scaleX, mmY + e.y * scaleY),
        2.5,
        Paint()..color = Colors.red,
      );
    }

    // Player on minimap
    canvas.drawCircle(
      Offset(mmX + player.x * scaleX, mmY + player.y * scaleY),
      3.5,
      Paint()..color = kColorBanana,
    );
  }

  @override
  bool shouldRepaint(GameRenderer oldDelegate) => true;
}
