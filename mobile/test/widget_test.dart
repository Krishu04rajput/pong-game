import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:droidpad/main.dart';

void main() {
  testWidgets('DroidPad controller screen renders', (tester) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const DroidPadApp());

    expect(find.text('DROIDPAD'), findsWidgets);
    expect(find.text('TOUCH TO PLAY'), findsOneWidget);
  });
}
