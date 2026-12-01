import 'package:flutter/material.dart';
import 'menu_page.dart';

void main() {
  runApp(const McOrderApp());
}

class McOrderApp extends StatelessWidget {
  const McOrderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'McOrder Basic',
      theme: ThemeData(
        primaryColor: const Color(0xFFDA291C),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFDA291C),
          primary: const Color(0xFFDA291C),
          secondary: const Color(0xFFFFC72C),
        ),
        useMaterial3: true,
      ),
      home: const MenuPage(),
    );
  }
}