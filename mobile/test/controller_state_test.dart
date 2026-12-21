import 'package:flutter_test/flutter_test.dart';
import 'package:droidpad/input/controller_state.dart';

void main() {
  group('ControllerState', () {
    test('tracks left and right sticks independently', () {
      final state = ControllerState();
      state.updateStick('left', const StickValue(.7, -.4));
      state.updateStick('right', const StickValue(-.2, .9));
      expect(state.left.x, closeTo(.7, .001));
      expect(state.right.y, closeTo(.9, .001));
      state.releaseStick('left');
      expect(state.left.x, 0);
      expect(state.right.y, closeTo(.9, .001));
    });

    test('tracks simultaneous button presses', () {
      final state = ControllerState();
      state.setPressed('A', true);
      state.setPressed('R1', true);
      expect(state.pressed, containsAll(['A', 'R1']));
      state.setPressed('A', false);
      expect(state.pressed, equals({'R1'}));
    });

    test('applies stick dead zone', () {
      final state = ControllerState()..deadZone = .12;
      state.updateStick('left', const StickValue(.05, .04));
      expect(state.left.x, 0);
      expect(state.left.y, 0);
    });
  });
}
