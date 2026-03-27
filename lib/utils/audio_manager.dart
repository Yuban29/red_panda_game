// Audio Manager - placeholder for future sound implementation
// Add audioplayers package to pubspec.yaml to enable sounds

class AudioManager {
  static final AudioManager _instance = AudioManager._internal();
  factory AudioManager() => _instance;
  AudioManager._internal();

  void playShoot() {}
  void playHit() {}
  void playEnemyDeath() {}
  void playPlayerDamage() {}
  void playPickup() {}
  void playLevelComplete() {}
}
