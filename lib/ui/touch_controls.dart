import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/constants.dart';

class TouchControls extends StatefulWidget {
  final void Function(double dx, double dy) onMove;
  final void Function(bool firing) onFire;
  final VoidCallback onSwitchWeapon;

  const TouchControls({
    super.key,
    required this.onMove,
    required this.onFire,
    required this.onSwitchWeapon,
  });

  @override
  State<TouchControls> createState() => _TouchControlsState();
}

class _TouchControlsState extends State<TouchControls> {
  // Joystick
  Offset? _joystickCenter;
  Offset _knobPos = Offset.zero;
  int? _joystickPointer;

  // Fire
  int? _firePointer;

  void _handlePointerDown(PointerDownEvent e, Size size) {
    if (e.position.dx < size.width / 2) {
      // Left side = joystick
      if (_joystickPointer == null) {
        setState(() {
          _joystickPointer = e.pointer;
          _joystickCenter = e.position;
          _knobPos = Offset.zero;
        });
      }
    } else {
      // Right side = fire
      if (_firePointer == null) {
        setState(() => _firePointer = e.pointer);
        widget.onFire(true);
      }
    }
  }

  void _handlePointerMove(PointerMoveEvent e) {
    if (e.pointer == _joystickPointer && _joystickCenter != null) {
      final delta = e.position - _joystickCenter!;
      final dist = delta.distance;
      final clamped = dist > kJoystickRadius
          ? delta / dist * kJoystickRadius
          : delta;
      setState(() => _knobPos = clamped);
      final normalized = clamped / kJoystickRadius;
      widget.onMove(normalized.dx, normalized.dy);
    }
  }

  void _handlePointerUp(PointerUpEvent e) {
    if (e.pointer == _joystickPointer) {
      setState(() {
        _joystickPointer = null;
        _joystickCenter = null;
        _knobPos = Offset.zero;
      });
      widget.onMove(0, 0);
    }
    if (e.pointer == _firePointer) {
      setState(() => _firePointer = null);
      widget.onFire(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (ctx, constraints) {
      final size = Size(constraints.maxWidth, constraints.maxHeight);
      return Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (e) => _handlePointerDown(e, size),
        onPointerMove: _handlePointerMove,
        onPointerUp: _handlePointerUp,
        child: Stack(
          children: [
            // Left half transparent
            Positioned(
              left: 0,
              top: 0,
              width: size.width / 2,
              height: size.height,
              child: Container(color: Colors.transparent),
            ),

            // Joystick base
            if (_joystickCenter != null)
              Positioned(
                left: _joystickCenter!.dx - kJoystickRadius,
                top: _joystickCenter!.dy - kJoystickRadius,
                child: CustomPaint(
                  size: Size(kJoystickRadius * 2, kJoystickRadius * 2),
                  painter: _JoystickPainter(knobOffset: _knobPos),
                ),
              ),

            // Fire button (bottom right)
            Positioned(
              right: 24,
              bottom: 40,
              child: GestureDetector(
                onTapDown: (_) => widget.onFire(true),
                onTapUp: (_) => widget.onFire(false),
                onTapCancel: () => widget.onFire(false),
                child: _ActionButton(
                  label: '🔥',
                  color: kColorRedPanda,
                  active: _firePointer != null,
                  size: 64,
                ),
              ),
            ),

            // Switch weapon button (above fire)
            Positioned(
              right: 110,
              bottom: 50,
              child: GestureDetector(
                onTap: widget.onSwitchWeapon,
                child: const _ActionButton(
                  label: '🔄',
                  color: Color(0xFF44667A),
                  active: false,
                  size: 50,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final bool active;
  final double size;

  const _ActionButton({
    required this.label,
    required this.color,
    required this.active,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? color : color.withOpacity(0.55),
        border: Border.all(color: Colors.white30, width: 2),
        boxShadow: active
            ? [BoxShadow(color: color.withOpacity(0.6), blurRadius: 12, spreadRadius: 3)]
            : [],
      ),
      child: Center(
        child: Text(label, style: TextStyle(fontSize: size * 0.38)),
      ),
    );
  }
}

class _JoystickPainter extends CustomPainter {
  final Offset knobOffset;
  const _JoystickPainter({required this.knobOffset});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Base ring
    canvas.drawCircle(center, kJoystickRadius,
        Paint()..color = Colors.white12..style = PaintingStyle.fill);
    canvas.drawCircle(center, kJoystickRadius,
        Paint()..color = Colors.white30..style = PaintingStyle.stroke..strokeWidth = 2);

    // Knob
    final knobCenter = center + knobOffset;
    canvas.drawCircle(knobCenter, kJoystickKnobRadius,
        Paint()..color = kColorRedPanda.withOpacity(0.85));
    canvas.drawCircle(knobCenter, kJoystickKnobRadius,
        Paint()..color = Colors.white38..style = PaintingStyle.stroke..strokeWidth = 2);
    // Shine
    canvas.drawCircle(
      knobCenter + const Offset(-4, -4),
      6,
      Paint()..color = Colors.white24,
    );
  }

  @override
  bool shouldRepaint(_JoystickPainter old) => old.knobOffset != knobOffset;
}
