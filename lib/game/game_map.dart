import 'package:flutter/material.dart';
import '../utils/constants.dart';

enum TileType { empty, wall, tree, door, enemySpawn, itemSpawn, exit }

class GameMap {
  final List<List<TileType>> tiles;
  final int width;
  final int height;

  GameMap({required this.tiles})
      : width = tiles[0].length,
        height = tiles.length;

  TileType tileAt(int col, int row) {
    if (row < 0 || row >= height || col < 0 || col >= width) return TileType.wall;
    return tiles[row][col];
  }

  bool isWall(int col, int row) {
    final t = tileAt(col, row);
    return t == TileType.wall || t == TileType.tree;
  }

  // World-space rect of a tile
  Rect tileRect(int col, int row) => Rect.fromLTWH(
    col * kTileSize, row * kTileSize, kTileSize, kTileSize);

  Color tileColor(TileType t) {
    switch (t) {
      case TileType.empty: return kColorLeaf.withOpacity(0.25);
      case TileType.wall:  return kColorDarkBrown;
      case TileType.tree:  return kColorLeaf;
      case TileType.door:  return const Color(0xFF8B6914);
      case TileType.exit:  return const Color(0xFF00FF99);
      default:             return kColorLeaf.withOpacity(0.25);
    }
  }
}
