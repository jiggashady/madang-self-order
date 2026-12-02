import 'package:flutter/material.dart';
import 'landing_page.dart';

void main() {
  runApp(const MadangApp());
}

class MadangApp extends StatelessWidget {
  const MadangApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Madang - QR Table Order',
      theme: ThemeData(
        primaryColor: const Color(0xFF4E342E), // Coklat Tua
        scaffoldBackgroundColor: const Color(0xFFFAF8F5), // Krem hangat lembut
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4E342E),
          primary: const Color(0xFF4E342E),   // Coklat
          secondary: const Color(0xFF2E7D32), // Hijau
        ),
        useMaterial3: true,
      ),
      home: const LandingPage(),
    );
  }
}