import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'game/game_engine.dart';
import 'rendering/game_renderer.dart';
import 'ui/touch_controls.dart';
import 'ui/hud.dart';
import 'ui/main_menu.dart';
import 'ui/game_over_screen.dart';
import 'utils/constants.dart';
import 'package:flutter/scheduler.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const RedPandaApp());
}

class RedPandaApp extends StatelessWidget {
  const RedPandaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Panda Rojo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.dark(
          primary: kColorRedPanda,
          secondary: kColorBamboo,
        ),
        fontFamily: 'monospace',
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late final GameEngine _engine;
  late final Ticker _ticker;
  Duration _lastTime = Duration.zero;

  @override
  void initState() {
    super.initState();
    _engine = GameEngine();
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    if (_lastTime == Duration.zero) {
      _lastTime = elapsed;
      return;
    }
    final dt = (elapsed - _lastTime).inMicroseconds / 1000000.0;
    _lastTime = elapsed;

    if (_engine.state == GameState.playing) {
      _engine.update(dt);
    } else if (_engine.state == GameState.levelComplete) {
      _engine.tickLevelComplete(dt);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _engine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: ListenableBuilder(
        listenable: _engine,
        builder: (context, _) {
          switch (_engine.state) {
            case GameState.menu:
              return MainMenuScreen(
                onStartGame: () {
                  _lastTime = Duration.zero;
                  _engine.startGame();
                },
              );
            case GameState.playing:
            case GameState.levelComplete:
              return _GameView(engine: _engine);
            case GameState.gameOver:
              return GameOverScreen(
                player: _engine.player,
                isVictory: _engine.currentLevel > 3,
                level: _engine.currentLevel,
                onRestart: () {
                  _lastTime = Duration.zero;
                  _engine.restart();
                },
              );
            case GameState.paused:
              return _GameView(engine: _engine);
          }
        },
      ),
    );
  }
}

class _GameView extends StatelessWidget {
  final GameEngine engine;
  const _GameView({required this.engine});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: GameRenderer(
            engine: engine,
            screenSize: MediaQuery.of(context).size,
          ),
        ),
        HudOverlay(engine: engine),
        if (engine.state == GameState.playing)
          TouchControls(
            onMove: engine.setMove,
            onFire: engine.setFiring,
            onSwitchWeapon: engine.switchWeapon,
          ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black45,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_levelName(engine.currentLevel)} · Kills: ${engine.player.kills}',
                style: const TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _levelName(int level) {
    switch (level) {
      case 1: return '🌿 Bosque Bambú';
      case 2: return '❄️ Montaña Nevada';
      case 3: return '🏯 Templo del Panda';
      default: return 'Nivel $level';
    }
  }
}
