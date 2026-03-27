import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/constants.dart';
import 'game_map.dart';
import 'player.dart';
import 'enemy.dart';
import 'projectile.dart';
import 'pickup.dart';
import 'weapon.dart';

class CollisionSystem {
  static void resolvePlayerWalls(Player player, GameMap map) {
    final r = kPlayerSize;
    final checks = [
      Offset(player.x - r, player.y - r),
      Offset(player.x + r, player.y - r),
      Offset(player.x - r, player.y + r),
      Offset(player.x + r, player.y + r),
    ];
    for (final c in checks) {
      final col = (c.dx / kTileSize).floor();
      final row = (c.dy / kTileSize).floor();
      if (map.isWall(col, row)) {
        final tileX = col * kTileSize;
        final tileY = row * kTileSize;
        final overlapLeft  = (player.x + r) - tileX;
        final overlapRight = (tileX + kTileSize) - (player.x - r);
        final overlapTop   = (player.y + r) - tileY;
        final overlapBot   = (tileY + kTileSize) - (player.y - r);
        final minOverlap = [overlapLeft, overlapRight, overlapTop, overlapBot].reduce(min);
        if (minOverlap == overlapLeft) player.x = tileX - r;
        else if (minOverlap == overlapRight) player.x = tileX + kTileSize + r;
        else if (minOverlap == overlapTop) player.y = tileY - r;
        else player.y = tileY + kTileSize + r;
      }
    }
  }

  static void resolveEnemyWalls(Enemy enemy, GameMap map) {
    final r = kEnemySize;
    final checks = [
      Offset(enemy.x - r, enemy.y - r),
      Offset(enemy.x + r, enemy.y - r),
      Offset(enemy.x - r, enemy.y + r),
      Offset(enemy.x + r, enemy.y + r),
    ];
    for (final c in checks) {
      final col = (c.dx / kTileSize).floor();
      final row = (c.dy / kTileSize).floor();
      if (map.isWall(col, row)) {
        final tileX = col * kTileSize;
        final tileY = row * kTileSize;
        final overlapLeft  = (enemy.x + r) - tileX;
        final overlapRight = (tileX + kTileSize) - (enemy.x - r);
        final overlapTop   = (enemy.y + r) - tileY;
        final overlapBot   = (tileY + kTileSize) - (enemy.y - r);
        final minOverlap = [overlapLeft, overlapRight, overlapTop, overlapBot].reduce(min);
        if (minOverlap == overlapLeft) enemy.x = tileX - r;
        else if (minOverlap == overlapRight) enemy.x = tileX + kTileSize + r;
        else if (minOverlap == overlapTop) enemy.y = tileY - r;
        else enemy.y = tileY + kTileSize + r;
      }
    }
  }

  static bool checkProjectileWall(Projectile p, GameMap map) {
    final col = (p.x / kTileSize).floor();
    final row = (p.y / kTileSize).floor();
    return map.isWall(col, row);
  }

  static bool circleOverlap(double ax, double ay, double ar, double bx, double by, double br) {
    final dx = ax - bx;
    final dy = ay - by;
    return dx * dx + dy * dy < (ar + br) * (ar + br);
  }

  static void checkProjectilesVsEnemies(List<Projectile> projectiles, List<Enemy> enemies) {
    for (final p in projectiles) {
      if (!p.active || !p.isPlayerProjectile) continue;
      for (final e in enemies) {
        if (!e.active || e.isDying) continue;
        if (circleOverlap(p.x, p.y, p.size, e.x, e.y, kEnemySize)) {
          e.takeDamage(p.damage);
          p.active = false;
          break;
        }
      }
    }
  }

  static void checkProjectilesVsPlayer(List<Projectile> projectiles, Player player) {
    for (final p in projectiles) {
      if (!p.active || p.isPlayerProjectile) continue;
      if (circleOverlap(p.x, p.y, p.size, player.x, player.y, kPlayerSize)) {
        player.takeDamage(p.damage);
        p.active = false;
      }
    }
  }

  static void checkPickups(List<Pickup> pickups, Player player) {
    for (final pu in pickups) {
      if (!pu.active) continue;
      if (circleOverlap(pu.x, pu.y, 15, player.x, player.y, kPlayerSize + 8)) {
        _applyPickup(pu, player);
        pu.active = false;
      }
    }
  }

  static void _applyPickup(Pickup pu, Player player) {
    switch (pu.type) {
      case PickupType.health:
        player.heal(30);
        break;
      case PickupType.ammo:
        final w = player.currentWeapon;
        if (!w.hasInfiniteAmmo) {
          w.ammo = min(w.maxAmmo, w.ammo + 15);
        }
        break;
      case PickupType.bananaShotgun:
        player.addWeapon(Weapon.bananaShotgun());
        break;
      case PickupType.bambooRifle:
        player.addWeapon(Weapon.bambooRifle());
        break;
    }
  }
}
