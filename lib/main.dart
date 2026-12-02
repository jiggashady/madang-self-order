import 'package:flutter/material.dart';
import 'screens/catalog/catalog_screen.dart';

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
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2D5A27),
          primary: const Color(0xFF2D5A27),
          secondary: const Color(0xFF6D4C41),
        ),
        useMaterial3: true,
      ),
      home: const CatalogScreen(
        tableNumber: 'Meja 12',
        guestCount: 2,
      ),
    );
  }
}