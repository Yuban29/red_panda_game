# 🦊 Panda Rojo: Aventura Salvaje

Un shooter top-down 2D para móviles (Android/iOS) desarrollado en **Flutter/Dart puro**, sin motores de juego externos. Todo el renderizado es procedural usando `CustomPainter` y `Canvas`.

---

## 📋 Requisitos Previos

- **Flutter SDK** ≥ 3.10.0 — [Instalar Flutter](https://flutter.dev/docs/get-started/install)
- **Android Studio** o **Xcode** (para iOS)
- Un dispositivo Android/iOS conectado **o** un emulador
- **Dart** (incluido con Flutter)

---

## 🚀 Instalación Paso a Paso

### 1. Instalar Flutter

Ve a: https://flutter.dev/docs/get-started/install

Elige tu sistema operativo y sigue las instrucciones. Al terminar, ejecuta:

```bash
flutter doctor
```

Todos los ítems deben mostrar ✅ (o al menos el de Flutter y el de tu plataforma objetivo).

---

### 2. Extraer el proyecto

Descomprime el archivo `red_panda_game.zip` en la carpeta que prefieras, por ejemplo:

```
C:\Proyectos\red_panda_game\     ← Windows
~/Proyectos/red_panda_game/      ← Mac/Linux
```

---

### 3. Instalar dependencias

Abre una terminal en la carpeta del proyecto y ejecuta:

```bash
cd red_panda_game
flutter pub get
```

---

### 4. Ejecutar el juego

#### En un dispositivo físico Android

1. Activa **Opciones de desarrollador** y **Depuración USB** en tu teléfono
2. Conecta el teléfono por USB
3. Ejecuta:

```bash
flutter run
```

#### En un emulador Android

1. Abre Android Studio → AVD Manager → inicia un emulador
2. Luego ejecuta:

```bash
flutter run
```

#### En iOS (Mac solamente)

```bash
flutter run
```

---

### 5. Compilar APK para Android (release)

```bash
flutter build apk --release
```

El archivo APK estará en:
```
build/app/outputs/flutter-apk/app-release.apk
```

Puedes instalar ese APK directamente en tu teléfono.

---

## 🎮 Controles

| Control | Acción |
|---------|--------|
| **Joystick izquierdo** | Mover al panda rojo |
| **Botón 🔥 (derecha)** | Disparar arma actual |
| **Botón 🔄 (derecha)** | Cambiar de arma |

---

## 🏹 Armas

| Arma | Emoji | Munición | Descripción |
|------|-------|----------|-------------|
| **Lanzador de Bellotas** | 🌰 | ∞ Infinita | Arma inicial, cadencia media |
| **Escopeta Banano** | 🍌 | 30 | Dispersión de 5 pellets, corto alcance |
| **Rifle de Bambú** | 🎋 | 20 | Alta precisión y daño, largo alcance |

Las armas 🍌 y 🎋 se encuentran en el mapa como pickups.

---

## 👾 Enemigos

| Enemigo | Descripción |
|---------|-------------|
| 🦊 **Zorro Saqueador** | Rápido, ataque a distancia, poca vida |
| 🐺 **Lobo Guardián** | Lento, cuerpo a cuerpo, mucha vida |
| 🐆 **Leopardo de las Nieves** | Flotador, disparo triple, vida media |

---

## 🗺️ Niveles

| Nivel | Nombre | Dificultad |
|-------|--------|------------|
| 1 | 🌿 Bosque Bambú | Fácil |
| 2 | ❄️ Montaña Nevada | Medio |
| 3 | 🏯 Templo del Panda | Difícil |

**Para pasar de nivel:** Elimina a todos los enemigos y llega al portal de salida (✨ EXIT).

---

## 💡 Consejos

- Recoge los corazones ❤️ para recuperar vida
- Cambia de arma con 🔄 cuando se te acabe la munición
- El minimapa (esquina inferior izquierda) muestra a los enemigos en rojo
- El Leopardo de las Nieves es el enemigo más peligroso — mantenlo lejos

---

## 🏗️ Estructura del Proyecto

```
red_panda_game/
├── lib/
│   ├── main.dart               # Punto de entrada, game loop
│   ├── game/
│   │   ├── game_engine.dart    # Motor del juego, estados
│   │   ├── player.dart         # Jugador (panda rojo)
│   │   ├── enemy.dart          # Enemigos con IA
│   │   ├── weapon.dart         # Sistema de armas
│   │   ├── projectile.dart     # Proyectiles
│   │   ├── pickup.dart         # Items recolectables
│   │   ├── game_map.dart       # Mapa de tiles
│   │   ├── levels.dart         # 3 niveles definidos
│   │   └── collision.dart      # Detección de colisiones
│   ├── rendering/
│   │   ├── game_renderer.dart  # Renderizado principal
│   │   ├── sprite_painter.dart # Sprites procedurales
│   │   └── effects.dart        # Partículas y efectos
│   ├── ui/
│   │   ├── hud.dart            # HUD (vida, munición, score)
│   │   ├── touch_controls.dart # Joystick y botones
│   │   ├── main_menu.dart      # Menú principal
│   │   └── game_over_screen.dart # Game Over / Victoria
│   └── utils/
│       ├── constants.dart      # Constantes y colores
│       └── audio_manager.dart  # Placeholder de audio
└── pubspec.yaml
```

---

## ❓ Problemas Frecuentes

**`flutter: command not found`**
→ Agrega Flutter al PATH de tu sistema. Ver guía oficial.

**`No connected devices`**
→ Conecta un dispositivo con depuración USB activada, o inicia un emulador.

**`Gradle build failed`**
→ Asegúrate de tener Android SDK instalado. Ejecuta `flutter doctor` para ver qué falta.

**La app se ve en modo retrato**
→ Rota el dispositivo — el juego usa orientación horizontal (landscape).

---

¡Buena suerte defendiendo el bosque! 🐼🌿
