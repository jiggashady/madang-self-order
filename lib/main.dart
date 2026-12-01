import 'package:flutter/material.dart';
import 'menu_page.dart';

void main() {
  runApp(const SolariaOrderApp());
}

class SolariaOrderApp extends StatelessWidget {
  const SolariaOrderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Solaria Order Basic',
      theme: ThemeData(
        primaryColor: const Color(0xFF6A1B9A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6A1B9A),
          primary: const Color(0xFF6A1B9A),
          secondary: const Color(0xFF9C27B0),
        ),
        useMaterial3: true,
      ),
      home: const MenuPage(),
    );
  }
}