import 'dart:math' as math;
import 'package:flutter/foundation.dart';

@immutable
class StickValue {
  const StickValue(this.x, this.y);
  final double x;
  final double y;
  static const neutral = StickValue(0, 0);

  StickValue normalized({double deadZone = 0.08, double sensitivity = 1}) {
    final sx = (x * sensitivity).clamp(-1.0, 1.0);
    final sy = (y * sensitivity).clamp(-1.0, 1.0);
    if (math.sqrt(sx * sx + sy * sy) < deadZone) return neutral;
    return StickValue(sx, sy);
  }
}

@immutable
class ControllerSnapshot {
  const ControllerSnapshot({
    this.left = StickValue.neutral,
    this.right = StickValue.neutral,
    this.pressed = const {},
  });
  final StickValue left;
  final StickValue right;
  final Set<String> pressed;
}

class ControllerState extends ChangeNotifier {
  StickValue left = StickValue.neutral;
  StickValue right = StickValue.neutral;
  final Set<String> _pressed = <String>{};
  double deadZone = 0.08;
  double sensitivity = 1;

  Set<String> get pressed => Set.unmodifiable(_pressed);

  void updateStick(String side, StickValue value) {
    final normalized = value.normalized(
      deadZone: deadZone,
      sensitivity: sensitivity,
    );
    if (side == 'left') {
      left = normalized;
    } else if (side == 'right') {
      right = normalized;
    } else {
      throw ArgumentError.value(side, 'side', 'Expected left or right');
    }
    notifyListeners();
  }

  void releaseStick(String side) => updateStick(side, StickValue.neutral);

  void setPressed(String control, bool down) {
    if (down) {
      _pressed.add(control);
    } else {
      _pressed.remove(control);
    }
    notifyListeners();
  }

  ControllerSnapshot snapshot() => ControllerSnapshot(
        left: left,
        right: right,
        pressed: Set.unmodifiable(_pressed),
      );

  void clear() {
    left = StickValue.neutral;
    right = StickValue.neutral;
    _pressed.clear();
    notifyListeners();
  }
}
