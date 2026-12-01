import 'package:flutter/material.dart';
import 'screens/catalog/catalog_screen.dart';

void main() {
  runApp(const SolariaApp());
}

class SolariaApp extends StatelessWidget {
  const SolariaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Solaria Self-Order',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5E2A84),
          primary: const Color(0xFF5E2A84),
        ),
        useMaterial3: true,
      ),
      home: const CatalogScreen(tableNumber: 'Meja 12'),
    );
  }
}