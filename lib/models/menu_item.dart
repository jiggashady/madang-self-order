import 'package:flutter/material.dart';

class AddOn {
  final String id;
  final String name;
  final int price;

  const AddOn({
    required this.id,
    required this.name,
    required this.price,
  });
}

class MenuItem {
  final String id;
  final String name;
  final String category;
  final int price;
  final String description;
  final bool hasSpiceOption;
  final List<AddOn> availableAddOns;
  final IconData icon;
  final Color cardTint;

  const MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    this.hasSpiceOption = false,
    this.availableAddOns = const [],
    this.icon = Icons.restaurant,
    this.cardTint = const Color(0xFFF3E5F5),
  });
}

class CartEntry {
  final MenuItem menuItem;
  int quantity;
  final String? spiceLevel;
  final List<AddOn> selectedAddOns;

  CartEntry({
    required this.menuItem,
    this.quantity = 1,
    this.spiceLevel,
    this.selectedAddOns = const [],
  });

  int get unitTotal {
    final addOnSum = selectedAddOns.fold<int>(0, (sum, item) => sum + item.price);
    return menuItem.price + addOnSum;
  }

  int get subtotal => unitTotal * quantity;
}

String formatRupiah(int amount) {
  final str = amount.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(str[i]);
  }
  return 'Rp $buffer';
}

const List<String> solariaCategories = [
  'Semua',
  'Nasi Goreng',
  'Mie & Kwetiau',
  'Chicken & Steak',
  'Camilan',
  'Minuman',
];

const List<AddOn> foodAddOns = [
  AddOn(id: 'ao1', name: 'Telur Ceplok', price: 6000),
  AddOn(id: 'ao2', name: 'Telur Dadar', price: 6000),
  AddOn(id: 'ao3', name: 'Ekstra Nasi Putih', price: 8000),
  AddOn(id: 'ao4', name: 'Ekstra Sambal Terasi', price: 3000),
];

const List<AddOn> drinkAddOns = [
  AddOn(id: 'dr1', name: 'Es (Ice)', price: 0),
  AddOn(id: 'dr2', name: 'Hangat (Hot)', price: 0),
  AddOn(id: 'dr3', name: 'Less Sugar', price: 0),
];

const List<MenuItem> dummySolariaMenus = [
  MenuItem(
    id: 'm1',
    name: 'Nasi Goreng Spesial',
    category: 'Nasi Goreng',
    price: 38000,
    description:
        'Nasi goreng khas Solaria dengan potongan ayam, bakso ikan, udang segar, telur orak-arik, dan acar timun.',
    hasSpiceOption: true,
    availableAddOns: foodAddOns,
    icon: Icons.rice_bowl,
    cardTint: Color(0xFFF3E5F5),
  ),
  MenuItem(
    id: 'm2',
    name: 'Nasi Goreng Teri Medan',
    category: 'Nasi Goreng',
    price: 39000,
    description:
        'Nasi goreng gurih dengan taburan teri Medan renyah, irisan cabai merah, daun bawang, dan telur.',
    hasSpiceOption: true,
    availableAddOns: foodAddOns,
    icon: Icons.rice_bowl,
    cardTint: Color(0xFFEDE7F6),
  ),
  MenuItem(
    id: 'm3',
    name: 'Kwetiau Siram Sapi',
    category: 'Mie & Kwetiau',
    price: 42000,
    description:
        'Kwetiau lembut disiram kuah kental gurih dengan irisan daging sapi empuk, sawi hijau, dan bawang putih.',
    hasSpiceOption: true,
    availableAddOns: foodAddOns,
    icon: Icons.ramen_dining,
    cardTint: Color(0xFFFCE4EC),
  ),
  MenuItem(
    id: 'm4',
    name: 'Mie Goreng Ayam',
    category: 'Mie & Kwetiau',
    price: 36000,
    description:
        'Mie kuning kenyal ditumis dengan suwiran daging ayam, sayuran segar, bakso, dan bumbu racikan Solaria.',
    hasSpiceOption: true,
    availableAddOns: foodAddOns,
    icon: Icons.ramen_dining,
    cardTint: Color(0xFFF3E5F5),
  ),
  MenuItem(
    id: 'm5',
    name: 'Chicken Cordon Bleu',
    category: 'Chicken & Steak',
    price: 48000,
    description:
        'Dada ayam fillet isi keju lumer dan daging asap berbalut tepung renyah, disajikan dengan kentang goreng dan saus.',
    hasSpiceOption: false,
    availableAddOns: [
      AddOn(id: 'ao3', name: 'Ekstra Nasi Putih', price: 8000),
      AddOn(id: 'ao5', name: 'Ekstra Saus Mushroom', price: 5000),
    ],
    icon: Icons.dinner_dining,
    cardTint: Color(0xFFEDE7F6),
  ),
  MenuItem(
    id: 'm6',
    name: 'Nasi Chicken Teriyaki',
    category: 'Chicken & Steak',
    price: 41000,
    description:
        'Potongan ayam fillet panggang dengan saus teriyaki manis gurih, salad kol mayo, dan nasi putih hangat.',
    hasSpiceOption: false,
    availableAddOns: foodAddOns,
    icon: Icons.bento,
    cardTint: Color(0xFFF3E5F5),
  ),
  MenuItem(
    id: 'm7',
    name: 'Bakwan Goreng (3 Pcs)',
    category: 'Camilan',
    price: 22000,
    description:
        'Bakwan udang dan sayuran goreng renyah di luar, lembut di dalam, lengkap dengan saus sambal.',
    hasSpiceOption: false,
    availableAddOns: [
      AddOn(id: 'ao4', name: 'Ekstra Sambal Terasi', price: 3000),
    ],
    icon: Icons.tapas,
    cardTint: Color(0xFFFCE4EC),
  ),
  MenuItem(
    id: 'm8',
    name: 'Es Teh Manis',
    category: 'Minuman',
    price: 10000,
    description: 'Teh melati seduh segar dengan tingkat kemanisan pas.',
    hasSpiceOption: false,
    availableAddOns: drinkAddOns,
    icon: Icons.local_cafe,
    cardTint: Color(0xFFEDE7F6),
  ),
  MenuItem(
    id: 'm9',
    name: 'Lemon Tea',
    category: 'Minuman',
    price: 16000,
    description: 'Perpaduan teh segar dan perasan lemon alami yang menyegarkan.',
    hasSpiceOption: false,
    availableAddOns: drinkAddOns,
    icon: Icons.local_drink,
    cardTint: Color(0xFFF3E5F5),
  ),
];