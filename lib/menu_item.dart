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

final List<MenuItem> madangMenuList = [
  MenuItem(
    id: '1',
    name: 'Nasi Liwet Komplit',
    category: 'Makanan Berat',
    price: 35000,
    icon: Icons.rice_bowl,
  ),
  MenuItem(
    id: '2',
    name: 'Ayam Bakar Madu',
    category: 'Makanan Berat',
    price: 32000,
    icon: Icons.dinner_dining,
  ),
  MenuItem(
    id: '3',
    name: 'Soto Betawi Daging',
    category: 'Makanan Berat',
    price: 38000,
    icon: Icons.soup_kitchen,
  ),
  MenuItem(
    id: '4',
    name: 'Tahu Walik Crispy',
    category: 'Camilan',
    price: 18000,
    icon: Icons.tapas,
  ),
  MenuItem(
    id: '5',
    name: 'Tempe Mendoan Hangat',
    category: 'Camilan',
    price: 15000,
    icon: Icons.bakery_dining,
  ),
  MenuItem(
    id: '6',
    name: 'Es Teh Pandan',
    category: 'Minuman',
    price: 10000,
    icon: Icons.local_drink,
  ),
  MenuItem(
    id: '7',
    name: 'Es Kopi Gula Aren',
    category: 'Minuman',
    price: 20000,
    icon: Icons.coffee,
  ),
];

// Helper format Rupiah
String formatRupiah(int number) {
  String str = number.toString();
  String result = '';
  int count = 0;
  for (int i = str.length - 1; i >= 0; i--) {
    result = str[i] + result;
    count++;
    if (count == 3 && i != 0) {
      result = '.$result';
      count = 0;
    }
  }
  return 'Rp $result';
}