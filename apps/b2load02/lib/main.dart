import 'package:flutter/material.dart';

import 'ui/home_screen.dart';

void main() {
  runApp(const LoadTestB2load02App());
}

class LoadTestB2load02App extends StatelessWidget {
  const LoadTestB2load02App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load test b2load02',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.teal,
      ),
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
    );
  }
}
