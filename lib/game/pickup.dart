import 'package:flutter/material.dart';
import '../utils/constants.dart';

enum PickupType { health, ammo, bananaShotgun, bambooRifle }

class Pickup {
  double x, y;
  final PickupType type;
  bool active = true;
  double bobTimer = 0;

  Pickup({required this.x, required this.y, required this.type});

  void update(double dt) {
    bobTimer += dt * 3;
  }

  double get bobOffset => bobTimer > 0 ? 3 * (bobTimer % (2 * 3.1416) < 3.1416 ? 1 : -1) * 0.5 : 0;

  Color get color {
    switch (type) {
      case PickupType.health: return Colors.red;
      case PickupType.ammo: return kColorBamboo;
      case PickupType.bananaShotgun: return kColorBanana;
      case PickupType.bambooRifle: return kColorBamboo;
    }
  }

  String get emoji {
    switch (type) {
      case PickupType.health: return '❤️';
      case PickupType.ammo: return '🌰';
      case PickupType.bananaShotgun: return '🍌';
      case PickupType.bambooRifle: return '🎋';
    }
  }

  Rect get bounds => Rect.fromCenter(
    center: Offset(x, y),
    width: kTileSize * 0.6,
    height: kTileSize * 0.6,
  );
}
