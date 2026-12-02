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
  final String imagePath;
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
    required this.imagePath,
    this.hasSpiceOption = false,
    this.availableAddOns = const [],
    this.icon = Icons.restaurant,
    this.cardTint = const Color(0xFFE8F5E9),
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

const List<String> madangCategories = [
  'Semua',
  'Nasi & Liwet',
  'Mie & Soto',
  'Lauk Bakar & Goreng',
  'Camilan',
  'Minuman',
];

const List<AddOn> foodAddOns = [
  AddOn(id: 'ao1', name: 'Telur Ceplok', price: 6000),
  AddOn(id: 'ao2', name: 'Telur Dadar Barendo', price: 7000),
  AddOn(id: 'ao3', name: 'Ekstra Nasi Putih', price: 7000),
  AddOn(id: 'ao4', name: 'Ekstra Sambal Bawang', price: 4000),
  AddOn(id: 'ao5', name: 'Kerupuk Kampung', price: 3000),
];

const List<AddOn> drinkAddOns = [
  AddOn(id: 'dr1', name: 'Es (Dingin)', price: 0),
  AddOn(id: 'dr2', name: 'Hangat', price: 0),
  AddOn(id: 'dr3', name: 'Gula Terpisah / Less Sugar', price: 0),
];

const List<MenuItem> dummyMadangMenus = [
  MenuItem(
    id: 'm1',
    name: 'Nasi Liwet Komplit Solo',
    category: 'Nasi & Liwet',
    price: 38000,
    description:
        'Nasi gurih dimasak santan dan rempah dengan suwiran ayam opor, telur pindang, sayur labu siam, dan areh.',
    imagePath: 'assets/images/nasi_liwet.jpg',
    hasSpiceOption: true,
    availableAddOns: foodAddOns,
    icon: Icons.rice_bowl,
    cardTint: Color(0xFFE8F5E9),
  ),
  MenuItem(
    id: 'm2',
    name: 'Nasi Goreng Jawa',
    category: 'Nasi & Liwet',
    price: 34000,
    description:
        'Nasi goreng bumbu ebi dan terasi khas Jawa dengan suwiran ayam kampung, telur orak-arik, dan acar timun.',
    imagePath: 'assets/images/nasgor_jawa.jpg',
    hasSpiceOption: true,
    availableAddOns: foodAddOns,
    icon: Icons.rice_bowl,
    cardTint: Color(0xFFEFEBE9),
  ),
  MenuItem(
    id: 'm3',
    name: 'Soto Kudus Ayam Kampung',
    category: 'Mie & Soto',
    price: 32000,
    description:
        'Kuah kaldu bening rempah hangat disajikan dalam mangkuk khas dengan suwiran ayam kampung, tauge, dan bawang goreng.',
    imagePath: 'assets/images/soto_kudus.jpg',
    hasSpiceOption: true,
    availableAddOns: [
      AddOn(id: 'ao3', name: 'Ekstra Nasi Putih', price: 7000),
      AddOn(id: 'ao6', name: 'Sate Telur Puyuh', price: 6000),
      AddOn(id: 'ao5', name: 'Kerupuk Kampung', price: 3000),
    ],
    icon: Icons.soup_kitchen,
    cardTint: Color(0xFFFFF8E1),
  ),
  MenuItem(
    id: 'm4',
    name: 'Bakmi Jawa Godog',
    category: 'Mie & Soto',
    price: 35000,
    description:
        'Mie kuning dan bihun dimasak dengan kaldu ayam kental, telur bebek, kol, tomat, dan taburan seledri segar.',
    imagePath: 'assets/images/bakmi_godog.jpg',
    hasSpiceOption: true,
    availableAddOns: foodAddOns,
    icon: Icons.ramen_dining,
    cardTint: Color(0xFFE8F5E9),
  ),
  MenuItem(
    id: 'm5',
    name: 'Ayam Bakar Kalasan',
    category: 'Lauk Bakar & Goreng',
    price: 40000,
    description:
        'Ayam ungkep bumbu gula merah dan air kelapa dibakar harum, lengkap dengan sambal terasi segar dan lalapan.',
    imagePath: 'assets/images/ayam_kalasan.jpg',
    hasSpiceOption: true,
    availableAddOns: foodAddOns,
    icon: Icons.dinner_dining,
    cardTint: Color(0xFFEFEBE9),
  ),
  MenuItem(
    id: 'm6',
    name: 'Empal Gepuk Serundeng',
    category: 'Lauk Bakar & Goreng',
    price: 45000,
    description:
        'Daging sapi empuk manis gurih dengan taburan serundeng kelapa sangrai, tahu goreng, dan sambal bajak.',
    imagePath: 'assets/images/empal_gepuk.jpg',
    hasSpiceOption: true,
    availableAddOns: foodAddOns,
    icon: Icons.bento,
    cardTint: Color(0xFFFFF8E1),
  ),
  MenuItem(
    id: 'm7',
    name: 'Tempe Mendoan (4 Pcs)',
    category: 'Camilan',
    price: 18000,
    description:
        'Tempe tipis khas Banyumas berbalut adonan tepung daun bawang yang digoreng setengah matang, disajikan dengan sambal kecap.',
    imagePath: 'assets/images/tempe_mendoan.jpg',
    hasSpiceOption: false,
    availableAddOns: [
      AddOn(id: 'ao4', name: 'Ekstra Sambal Bawang', price: 4000),
    ],
    icon: Icons.tapas,
    cardTint: Color(0xFFE8F5E9),
  ),
  MenuItem(
    id: 'm8',
    name: 'Es Dawet Ayu Banjarnegara',
    category: 'Minuman',
    price: 16000,
    description:
        'Cendol pandan hijau lembut berpadu kuah santan gurih, gula aren cair asli, dan potongan nangka harum.',
    imagePath: 'assets/images/es_dawet.jpg',
    hasSpiceOption: false,
    availableAddOns: drinkAddOns,
    icon: Icons.local_drink,
    cardTint: Color(0xFFE8F5E9),
  ),
  MenuItem(
    id: 'm9',
    name: 'Wedang Jahe Gula Aren',
    category: 'Minuman',
    price: 15000,
    description:
        'Seduhan jahe merah bakar dengan serai dan gula aren murni yang menghangatkan tenggorokan.',
    imagePath: 'assets/images/wedang_jahe.jpg',
    hasSpiceOption: false,
    availableAddOns: drinkAddOns,
    icon: Icons.local_cafe,
    cardTint: Color(0xFFEFEBE9),
  ),
];