// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../input/controller_state.dart';

class AnalogStick extends StatefulWidget {
  const AnalogStick({
    super.key,
    required this.side,
    required this.onChanged,
    required this.onReleased,
  });

  final String side;
  final ValueChanged<StickValue> onChanged;
  final VoidCallback onReleased;

  @override
  State<AnalogStick> createState() => _AnalogStickState();
}

class _AnalogStickState extends State<AnalogStick> {
  int? _activePointer;
  Offset _knob = Offset.zero;

  void _move(PointerEvent event, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * .31;
    var delta = event.localPosition - center;
    if (delta.distance > radius) delta = delta / delta.distance * radius;
    setState(() => _knob = delta);
    widget.onChanged(StickValue(
      (delta.dx / radius).clamp(-1.0, 1.0),
      (-delta.dy / radius).clamp(-1.0, 1.0),
    ));
  }

  void _end(PointerEvent event) {
    if (_activePointer != event.pointer) return;
    _activePointer = null;
    setState(() => _knob = Offset.zero);
    widget.onReleased();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (event) {
              if (_activePointer != null) return;
              _activePointer = event.pointer;
              _move(event, size);
            },
            onPointerMove: (event) {
              if (_activePointer == event.pointer) _move(event, size);
            },
            onPointerUp: _end,
            onPointerCancel: _end,
            child: CustomPaint(
              painter: _StickPainter(_knob),
              child: const SizedBox.expand(),
            ),
          );
        },
      );
}

class _StickPainter extends CustomPainter {
  const _StickPainter(this.knob);
  final Offset knob;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * .43;
    final base = Paint()..color = const Color(0xFF1A2B39);
    final ring = Paint()
      ..color = const Color(0xFF55E6E0).withValues(alpha: .7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final glow = Paint()
      ..color = const Color(0xFF55E6E0).withValues(alpha: .15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(center, radius, glow);
    canvas.drawCircle(center, radius, base);
    canvas.drawCircle(center, radius, ring);
    canvas.drawCircle(center, radius * .65, ring..color = ring.color.withValues(alpha: .2));
    canvas.drawCircle(center + knob, radius * .42, glow);
    canvas.drawCircle(center + knob, radius * .39, base..color = const Color(0xFF294354));
    canvas.drawCircle(center + knob, radius * .39, ring..color = const Color(0xFF55E6E0));
  }

  @override
  bool shouldRepaint(covariant _StickPainter oldDelegate) =>
      oldDelegate.knob != knob;
}
