import 'game_map.dart';
import 'enemy.dart';
import 'pickup.dart';
import '../utils/constants.dart';

// Tile shorthand
const _ = TileType.empty;
const W = TileType.wall;
const T = TileType.tree;
const D = TileType.door;
const E = TileType.enemySpawn;
const I = TileType.itemSpawn;
const X = TileType.exit;

class LevelData {
  final GameMap map;
  final List<Enemy> enemies;
  final List<Pickup> pickups;
  final double playerStartX;
  final double playerStartY;
  final String name;

  LevelData({
    required this.map,
    required this.enemies,
    required this.pickups,
    required this.playerStartX,
    required this.playerStartY,
    required this.name,
  });
}

LevelData buildLevel(int level) {
  switch (level) {
    case 1: return _level1();
    case 2: return _level2();
    case 3: return _level3();
    default: return _level3();
  }
}

double _cx(int col) => col * kTileSize + kTileSize / 2;
double _cy(int row) => row * kTileSize + kTileSize / 2;

LevelData _level1() {
  final tiles = [
    [W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W],
    [W,_,_,_,_,_,_,_,_,W,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,W],
    [W,_,T,T,_,_,_,T,_,W,_,T,_,_,T,_,_,T,_,_,_,T,_,_,_,_,_,_,_,W],
    [W,_,T,_,_,_,_,_,_,W,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,W],
    [W,_,_,_,_,_,_,_,_,D,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,T,T,_,_,W],
    [W,_,_,_,_,T,_,_,_,W,_,_,_,T,_,_,_,_,_,T,_,_,_,_,_,T,_,_,_,W],
    [W,_,_,_,_,_,_,_,_,W,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,W],
    [W,W,W,W,D,W,W,W,W,W,_,_,_,_,_,_,_,_,_,_,_,_,T,_,_,_,_,_,_,W],
    [W,_,_,_,_,_,_,_,_,_,_,T,_,_,_,_,T,_,_,_,_,_,_,_,_,_,_,_,_,W],
    [W,_,T,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,T,_,W],
    [W,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,W],
    [W,_,_,_,T,_,_,_,_,_,_,_,W,W,W,W,D,W,W,W,_,_,_,_,_,_,_,_,_,W],
    [W,_,_,_,_,_,_,_,_,_,_,_,W,_,_,_,_,_,_,W,_,_,_,_,_,T,_,_,_,W],
    [W,_,_,_,_,_,_,_,_,_,_,_,W,_,_,T,_,_,_,W,_,_,_,_,_,_,_,_,_,W],
    [W,_,_,T,_,_,_,_,_,_,_,_,W,_,_,_,_,_,_,W,_,_,_,_,_,_,_,_,_,W],
    [W,_,_,_,_,_,_,_,_,_,_,_,D,_,_,_,_,_,_,W,_,_,_,T,_,_,_,_,_,W],
    [W,_,_,_,_,_,_,_,_,_,_,_,W,_,_,_,_,_,_,W,_,_,_,_,_,_,_,_,_,W],
    [W,_,_,_,_,T,_,_,_,T,_,_,W,W,W,W,W,W,W,W,_,_,_,_,_,_,_,_,_,W],
    [W,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,X,W],
    [W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W],
  ];

  return LevelData(
    map: GameMap(tiles: tiles),
    name: 'Bosque Bambú',
    playerStartX: _cx(2),
    playerStartY: _cy(2),
    enemies: [
      FoxRaider(x: _cx(12), y: _cy(3)),
      FoxRaider(x: _cx(20), y: _cy(5)),
      WolfGuard(x: _cx(15), y: _cy(9)),
      FoxRaider(x: _cx(25), y: _cy(10)),
      WolfGuard(x: _cx(14), y: _cy(14)),
      FoxRaider(x: _cx(22), y: _cy(16)),
    ],
    pickups: [
      Pickup(x: _cx(5), y: _cy(9), type: PickupType.health),
      Pickup(x: _cx(17), y: _cy(14), type: PickupType.bananaShotgun),
      Pickup(x: _cx(8), y: _cy(15), type: PickupType.ammo),
    ],
  );
}

LevelData _level2() {
  final tiles = [
    [W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W],
    [W,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,W],
    [W,_,T,T,T,_,_,T,_,W,W,W,W,W,D,W,W,W,W,_,T,_,_,_,T,T,_,T,_,W],
    [W,_,T,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,W,_,_,_,_,_,_,T,_,_,_,W],
    [W,_,_,_,_,_,T,_,_,_,T,_,_,T,_,T,_,_,W,_,_,_,_,_,_,_,_,_,_,W],
    [W,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,D,_,_,_,_,T,_,_,_,T,_,W],
    [W,_,T,_,_,_,_,_,_,W,W,D,W,W,_,_,_,_,W,_,_,_,_,_,_,_,_,_,_,W],
    [W,_,_,_,_,_,_,_,_,W,_,_,_,W,_,_,_,_,W,W,W,D,W,W,W,_,_,_,_,W],
    [W,W,W,D,W,W,W,_,_,W,_,T,_,W,_,T,_,_,_,_,_,_,_,_,W,_,_,_,_,W],
    [W,_,_,_,_,_,W,_,_,W,_,_,_,W,_,_,_,_,_,_,_,T,_,_,W,_,T,_,_,W],
    [W,_,T,_,_,_,W,_,_,D,_,_,_,D,_,_,T,_,_,_,_,_,_,_,W,_,_,_,_,W],
    [W,_,_,_,T,_,W,_,_,W,_,_,_,W,_,_,_,_,_,_,_,_,_,_,W,_,_,T,_,W],
    [W,_,_,_,_,_,W,_,_,W,_,T,_,W,_,_,_,_,W,W,W,W,W,W,W,_,_,_,_,W],
    [W,_,_,_,_,_,W,_,_,W,W,W,W,W,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,W],
    [W,W,W,D,W,W,W,_,_,_,_,_,_,_,_,T,_,_,_,T,_,_,_,T,_,_,_,_,_,W],
    [W,_,_,_,_,_,_,_,_,_,_,T,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,W],
    [W,_,T,_,_,_,_,T,_,_,_,_,_,_,_,_,T,_,_,_,_,_,T,_,_,_,T,_,_,W],
    [W,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,W],
    [W,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,X,W],
    [W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W],
  ];

  return LevelData(
    map: GameMap(tiles: tiles),
    name: 'Montaña Nevada',
    playerStartX: _cx(2),
    playerStartY: _cy(1),
    enemies: [
      FoxRaider(x: _cx(11), y: _cy(3)),
      WolfGuard(x: _cx(11), y: _cy(11)),
      SnowLeopard(x: _cx(21), y: _cy(3)),
      FoxRaider(x: _cx(21), y: _cy(9)),
      WolfGuard(x: _cx(15), y: _cy(15)),
      SnowLeopard(x: _cx(26), y: _cy(9)),
      FoxRaider(x: _cx(20), y: _cy(17)),
      WolfGuard(x: _cx(5), y: _cy(17)),
    ],
    pickups: [
      Pickup(x: _cx(3), y: _cy(10), type: PickupType.health),
      Pickup(x: _cx(15), y: _cy(5), type: PickupType.bambooRifle),
      Pickup(x: _cx(22), y: _cy(15), type: PickupType.health),
      Pickup(x: _cx(7), y: _cy(6), type: PickupType.ammo),
    ],
  );
}

LevelData _level3() {
  final tiles = [
    [W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W],
    [W,_,_,_,_,_,_,_,_,_,T,_,_,_,_,_,_,_,_,_,T,_,_,_,_,_,_,_,_,W],
    [W,_,T,_,T,_,W,W,W,W,W,W,W,W,D,W,W,W,W,W,W,W,W,_,T,_,_,T,_,W],
    [W,_,_,_,_,_,W,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,W,_,_,_,_,_,_,W],
    [W,_,T,_,_,_,W,_,T,_,_,T,_,_,T,_,_,T,_,_,T,_,W,_,_,T,_,_,_,W],
    [W,_,_,_,_,_,D,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,D,_,_,_,_,_,_,W],
    [W,_,_,T,_,_,W,_,_,_,W,W,W,D,W,W,W,W,W,_,_,_,W,_,_,_,T,_,_,W],
    [W,W,W,W,D,W,W,_,_,_,W,_,_,_,_,_,_,_,W,_,_,_,W,W,W,D,W,W,W,W],
    [W,_,_,_,_,_,_,_,_,_,W,_,T,_,_,T,_,_,W,_,_,_,_,_,_,_,_,_,_,W],
    [W,_,T,_,_,_,_,_,_,_,W,_,_,_,_,_,_,_,W,_,_,_,_,_,_,_,T,_,_,W],
    [W,_,_,_,_,_,_,_,_,_,D,_,_,_,X,_,_,_,D,_,_,_,_,_,_,_,_,_,_,W],
    [W,_,_,_,T,_,_,_,_,_,W,_,_,_,_,_,_,_,W,_,_,_,_,T,_,_,_,_,_,W],
    [W,_,_,_,_,_,_,_,_,_,W,_,T,_,_,T,_,_,W,_,_,_,_,_,_,_,_,_,_,W],
    [W,W,W,D,W,W,W,_,_,_,W,W,W,W,W,W,W,W,W,_,_,_,W,W,W,D,W,W,W,W],
    [W,_,_,_,_,_,W,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,W,_,_,_,_,_,_,W],
    [W,_,T,_,_,_,W,_,T,_,_,_,T,_,_,T,_,_,T,_,_,_,W,_,T,_,_,T,_,W],
    [W,_,_,_,_,_,D,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,D,_,_,_,_,_,_,W],
    [W,_,_,T,_,_,W,_,_,T,_,_,_,_,_,_,_,_,_,T,_,_,W,_,_,_,T,_,_,W],
    [W,_,_,_,_,_,W,W,W,W,W,W,W,W,D,W,W,W,W,W,W,W,W,_,_,_,_,_,_,W],
    [W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W],
  ];

  return LevelData(
    map: GameMap(tiles: tiles),
    name: 'Templo del Panda',
    playerStartX: _cx(2),
    playerStartY: _cy(1),
    enemies: [
      FoxRaider(x: _cx(15), y: _cy(4)),
      WolfGuard(x: _cx(12), y: _cy(10)),
      SnowLeopard(x: _cx(7), y: _cy(9)),
      FoxRaider(x: _cx(7), y: _cy(16)),
      WolfGuard(x: _cx(23), y: _cy(9)),
      SnowLeopard(x: _cx(23), y: _cy(16)),
      FoxRaider(x: _cx(15), y: _cy(16)),
      WolfGuard(x: _cx(3), y: _cy(15)),
      SnowLeopard(x: _cx(26), y: _cy(15)),
      FoxRaider(x: _cx(13), y: _cy(7)),
    ],
    pickups: [
      Pickup(x: _cx(3), y: _cy(8), type: PickupType.health),
      Pickup(x: _cx(27), y: _cy(8), type: PickupType.health),
      Pickup(x: _cx(5), y: _cy(5), type: PickupType.bambooRifle),
      Pickup(x: _cx(24), y: _cy(5), type: PickupType.bananaShotgun),
      Pickup(x: _cx(15), y: _cy(12), type: PickupType.ammo),
    ],
  );
}
