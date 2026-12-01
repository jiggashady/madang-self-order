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

// Daftar data menu
final List<MenuItem> dummyMenuList = [
  MenuItem(
    id: '1',
    name: 'Big Mac',
    category: 'Burger',
    price: 45000,
    icon: Icons.lunch_dining,
  ),
  MenuItem(
    id: '2',
    name: 'Cheeseburger',
    category: 'Burger',
    price: 32000,
    icon: Icons.lunch_dining,
  ),
  MenuItem(
    id: '3',
    name: 'PaNas 1 Ayam Krispy',
    category: 'Ayam',
    price: 38000,
    icon: Icons.kebab_dining,
  ),
  MenuItem(
    id: '4',
    name: 'McSpicy Chicken',
    category: 'Ayam',
    price: 42000,
    icon: Icons.kebab_dining,
  ),
  MenuItem(
    id: '5',
    name: 'Coca-Cola Regular',
    category: 'Minuman',
    price: 12000,
    icon: Icons.local_drink,
  ),
  MenuItem(
    id: '6',
    name: 'McFlurry Oreo',
    category: 'Minuman',
    price: 18000,
    icon: Icons.icecream,
  ),
];