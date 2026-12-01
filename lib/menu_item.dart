import 'package:flutter/material.dart';

class MenuItem {
  final String id;
  final String name;
  final String category;
  final int price;
  final IconData icon;

  MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.icon,
  });
}

// Daftar data menu Solaria
final List<MenuItem> dummyMenuList = [
  MenuItem(
    id: '1',
    name: 'Nasi Goreng Bebek Cabe Ijo',
    category: 'Nasi',
    price: 46000,
    icon: Icons.rice_bowl,
  ),
  MenuItem(
    id: '2',
    name: 'Nasi Ayam Goreng Mentega',
    category: 'Nasi',
    price: 42000,
    icon: Icons.dinner_dining,
  ),
  MenuItem(
    id: '3',
    name: 'Kwetiau Siram Sapi',
    category: 'Mie & Kwetiau',
    price: 44000,
    icon: Icons.ramen_dining,
  ),
  MenuItem(
    id: '4',
    name: 'Mie Goreng Ayam',
    category: 'Mie & Kwetiau',
    price: 38000,
    icon: Icons.ramen_dining,
  ),
  MenuItem(
    id: '5',
    name: 'Nasi Fu Yung Hai',
    category: 'Nasi',
    price: 43000,
    icon: Icons.rice_bowl,
  ),
  MenuItem(
    id: '6',
    name: 'Es Teh Manis',
    category: 'Minuman',
    price: 11000,
    icon: Icons.local_drink,
  ),
  MenuItem(
    id: '7',
    name: 'Es Jeruk Segar',
    category: 'Minuman',
    price: 16000,
    icon: Icons.local_drink,
  ),
];