import 'package:flutter/material.dart';
import 'screens/controller_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DroidPadApp());
}

class DroidPadApp extends StatelessWidget {
  const DroidPadApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'DroidPad',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF080D14),
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF55E6E0),
            secondary: Color(0xFF9A7BFF),
            surface: Color(0xFF111A25),
          ),
          useMaterial3: true,
        ),
        home: const ControllerScreen(),
      );
}
