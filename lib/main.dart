import 'package:flutter/material.dart';
import 'screens/session/landing_page.dart';

void main() {
  runApp(const MadangApp());
}

class MadangApp extends StatelessWidget {
  const MadangApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Madang - Self-Order Resto',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFAF8F5),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2D5A27),
          primary: const Color(0xFF2D5A27),
          secondary: const Color(0xFF6D4C41),
        ),
        useMaterial3: true,
      ),
      home: const LandingPage(),
    );
  }
}