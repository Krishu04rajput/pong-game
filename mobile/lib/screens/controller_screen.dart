import 'package:flutter/material.dart';
import '../input/controller_state.dart';
import '../widgets/analog_stick.dart';
import '../widgets/hold_button.dart';

class ControllerScreen extends StatefulWidget {
  const ControllerScreen({super.key});

  @override
  State<ControllerScreen> createState() => _ControllerScreenState();
}

class _ControllerScreenState extends State<ControllerScreen> {
  final _input = ControllerState();
  bool _connectionOpen = false;
  bool _layoutEdit = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Widget _button(String label, {bool compact = false, Color? color}) =>
      HoldButton(
        label: label,
        compact: compact,
        accent: color ?? const Color(0xFF55E6E0),
        onChanged: (down) => _input.setPressed(label, down),
      );

  Widget _dpad() => SizedBox(
        width: 132,
        height: 132,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(top: 0, child: _button('↑', compact: true)),
            Positioned(bottom: 0, child: _button('↓', compact: true)),
            Positioned(left: 0, child: _button('←', compact: true)),
            Positioned(right: 0, child: _button('→', compact: true)),
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFF172330),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ],
        ),
      );

  Widget _faceButtons() => SizedBox(
        width: 148,
        height: 148,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(top: 0, child: _button('Y', color: const Color(0xFFF4C95D))),
            Positioned(right: 0, child: _button('B', color: const Color(0xFFFF7188))),
            Positioned(bottom: 0, child: _button('A', color: const Color(0xFF62D69A))),
            Positioned(left: 0, child: _button('X', color: const Color(0xFF70A7FF))),
          ],
        ),
      );

  Widget _stick(String side) => SizedBox(
        width: 142,
        height: 142,
        child: AnalogStick(
          side: side,
          onChanged: (value) => _input.updateStick(side, value),
          onReleased: () => _input.releaseStick(side),
        ),
      );

  Widget _topBar() => Row(
        children: [
          const Icon(Icons.gamepad_rounded, color: Color(0xFF55E6E0), size: 25),
          const SizedBox(width: 8),
          const Text('DROIDPAD',
              style: TextStyle(letterSpacing: 2.4, fontWeight: FontWeight.w900)),
          const SizedBox(width: 12),
          const Icon(Icons.circle, size: 7, color: Color(0xFFFFC857)),
          const SizedBox(width: 6),
          const Text('LOCAL INPUT DEMO',
              style: TextStyle(color: Colors.white38, fontSize: 9, letterSpacing: 1.2)),
          const Spacer(),
          IconButton(
            tooltip: 'Connection status',
            onPressed: () => setState(() => _connectionOpen = !_connectionOpen),
            icon: const Icon(Icons.wifi_tethering_rounded, color: Color(0xFF55E6E0)),
          ),
          IconButton(
            tooltip: 'Layout mode',
            onPressed: () => setState(() => _layoutEdit = !_layoutEdit),
            icon: Icon(_layoutEdit ? Icons.check_circle : Icons.tune_rounded),
          ),
        ],
      );

  Widget _connectionPanel() => Positioned(
        top: 58,
        right: 12,
        child: Container(
          width: 240,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF14202C),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF55E6E0).withOpacity(.35)),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('CONNECTION',
                  style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.4)),
              SizedBox(height: 12),
              Row(children: [
                Icon(Icons.circle, color: Color(0xFFFFC857), size: 9),
                SizedBox(width: 8),
                Text('Not connected', style: TextStyle(color: Colors.white70)),
              ]),
              SizedBox(height: 8),
              Text('Receiver discovery is planned for Milestone 02.',
                  style: TextStyle(color: Colors.white38, fontSize: 11)),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Column(
                    children: [
                      _topBar(),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      _button('L1', compact: true),
                                      _button('L2', compact: true),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                                    children: [_stick('left'), _dpad()],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: constraints.maxWidth * .18,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text('DROIDPAD',
                                      style: TextStyle(
                                        color: Colors.white10,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 17,
                                        letterSpacing: 2.5,
                                      )),
                                  const SizedBox(height: 14),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      _button('SELECT', compact: true),
                                      const SizedBox(width: 7),
                                      _button('START', compact: true),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    _layoutEdit ? 'LAYOUT EDIT MODE' : 'TOUCH TO PLAY',
                                    style: const TextStyle(
                                      color: Colors.white30,
                                      fontSize: 9,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  AnimatedBuilder(
                                    animation: _input,
                                    builder: (context, _) => Text(
                                      '${_input.pressed.length} ACTIVE',
                                      style: const TextStyle(
                                        color: Color(0xFF55E6E0),
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      _button('R1', compact: true),
                                      _button('R2', compact: true),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                                    children: [_faceButtons(), _stick('right')],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (_connectionOpen) _connectionPanel(),
                if (_layoutEdit)
                  const Positioned(
                    left: 12,
                    bottom: 8,
                    child: Text(
                      'Layout editor placeholder — drag and save arrives in a later UI pass.',
                      style: TextStyle(color: Color(0xFF9BE9E4), fontSize: 10),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
}
