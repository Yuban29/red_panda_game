import 'dart:math';
import 'package:flutter/material.dart';
import 'player.dart';
import 'enemy.dart';
import 'projectile.dart';
import 'pickup.dart';
import 'game_map.dart';
import 'levels.dart';
import 'collision.dart';
import '../rendering/effects.dart';
import '../utils/constants.dart';

enum GameState { menu, playing, paused, levelComplete, gameOver }

class GameEngine extends ChangeNotifier {
  GameState state = GameState.menu;
  late Player player;
  late GameMap map;
  late List<Enemy> enemies;
  late List<Projectile> projectiles;
  late List<Pickup> pickups;
  final EffectsSystem effects = EffectsSystem();

  int currentLevel = 1;
  static const int maxLevels = 3;
  double levelCompleteTimer = 0;

  // Input state
  double moveX = 0;
  double moveY = 0;
  bool firing = false;
  double fireTimer = 0;

  void startGame() {
    currentLevel = 1;
    _loadLevel(currentLevel);
    state = GameState.playing;
    notifyListeners();
  }

  void _loadLevel(int level) {
    final data = buildLevel(level);
    map = data.map;
    enemies = data.enemies;
    pickups = data.pickups;
    projectiles = [];
    player = Player(x: data.playerStartX, y: data.playerStartY);
    effects.particles.clear();
    levelCompleteTimer = 0;
  }

  void _nextLevel() {
    if (currentLevel >= maxLevels) {
      currentLevel++; // Mark as beyond last level (victory)
      state = GameState.gameOver; // Win condition
      notifyListeners();
      return;
    }
    currentLevel++;
    // Keep player health and weapons between levels
    final oldPlayer = player;
    _loadLevel(currentLevel);
    player.health = oldPlayer.health;
    player.score = oldPlayer.score;
    player.kills = oldPlayer.kills;
    for (final w in oldPlayer.weapons.skip(1)) {
      player.addWeapon(w);
    }
    state = GameState.playing;
    notifyListeners();
  }

  void update(double dt) {
    if (state != GameState.playing) return;
    dt = dt.clamp(0, 0.05); // cap at 50ms

    // Fire
    if (firing) {
      final projs = player.tryFire();
      projectiles.addAll(projs);
    }

    // Movement direction (normalized)
    double dx = moveX, dy = moveY;
    final len = sqrt(dx * dx + dy * dy);
    if (len > 1) { dx /= len; dy /= len; }

    player.update(dt, dx, dy);
    CollisionSystem.resolvePlayerWalls(player, map);

    // Clamp to map
    player.x = player.x.clamp(kPlayerSize, map.width * kTileSize - kPlayerSize);
    player.y = player.y.clamp(kPlayerSize, map.height * kTileSize - kPlayerSize);

    // Enemies
    final enemyProjectiles = <Projectile>[];
    for (final e in enemies) {
      if (!e.active) continue;
      final prevAlive = !e.isDying;
      e.update(dt, player.x, player.y, enemyProjectiles);
      CollisionSystem.resolveEnemyWalls(e, map);
      // Death effect
      if (prevAlive && e.isDying) {
        effects.spawnDeathEffect(e.x, e.y, e.baseColor);
        player.score += e.scoreValue;
        player.kills++;
      }
    }
    projectiles.addAll(enemyProjectiles);

    // Projectiles
    for (final p in projectiles) {
      p.update(dt);
      if (CollisionSystem.checkProjectileWall(p, map)) {
        p.active = false;
        effects.spawnHitEffect(p.x, p.y, p.color);
      }
    }

    // Collisions
    CollisionSystem.checkProjectilesVsEnemies(projectiles, enemies);
    CollisionSystem.checkProjectilesVsPlayer(projectiles, player);
    CollisionSystem.checkPickups(pickups, player);

    // Cleanup
    projectiles.removeWhere((p) => !p.active);
    enemies.removeWhere((e) => !e.active);
    pickups.removeWhere((p) => !p.active);

    // Effects
    effects.update(dt);

    // Check exit tile
    final pCol = (player.x / kTileSize).floor();
    final pRow = (player.y / kTileSize).floor();
    if (map.tileAt(pCol, pRow) == TileType.exit && enemies.isEmpty) {
      state = GameState.levelComplete;
      levelCompleteTimer = 2.5;
    }

    // Player death
    if (!player.alive) {
      state = GameState.gameOver;
    }

    notifyListeners();
  }

  void tickLevelComplete(double dt) {
    if (state != GameState.levelComplete) return;
    levelCompleteTimer -= dt;
    if (levelCompleteTimer <= 0) _nextLevel();
    notifyListeners();
  }

  void setMove(double x, double y) {
    moveX = x; moveY = y;
    if (x != 0 || y != 0) player.angle = atan2(y, x);
  }

  void setFiring(bool v) => firing = v;

  void switchWeapon() => player.nextWeapon();

  void restart() {
    startGame();
  }

  // Win = all levels cleared
  bool get isVictory => currentLevel > maxLevels;
}
