import 'package:flutter/material.dart';
import 'menu_item.dart';
import 'checkout_page.dart';

class MenuPage extends StatefulWidget {
  final String customerName;

  const MenuPage({super.key, required this.customerName});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  final List<String> _categories = [
    'Semua',
    'Makanan Berat',
    'Camilan',
    'Minuman',
  ];
  String _selectedCategory = 'Semua';
  String _tableNumber = ''; // Nomor meja wajib diisi sebelum checkout
  final Map<String, int> _cart = {};

  @override
  void initState() {
    super.initState();
    // Munculkan popup input nomor meja saat pertama kali masuk halaman menu
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showTableInputDialog();
    });
  }

  // Dialog Input Nomor Meja
  void _showTableInputDialog() {
    final TextEditingController tableController =
        TextEditingController(text: _tableNumber);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.table_restaurant, color: Color(0xFF4E342E)),
              SizedBox(width: 8),
              Text('Nomor Meja'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Masukkan nomor meja yang tertera pada stiker QR di mejamu:',
              ),
              const SizedBox(height: 12),
              TextField(
                controller: tableController,
                keyboardType: TextInputType.number,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Contoh: 12',
                  prefixIcon: const Icon(Icons.qr_code),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                if (tableController.text.trim().isNotEmpty) {
                  setState(() {
                    _tableNumber = tableController.text.trim();
                  });
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Nomor meja tidak boleh kosong!'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: const Text('Simpan Meja'),
            ),
          ],
        );
      },
    );
  }

  void _addItem(String id) {
    setState(() {
      _cart[id] = (_cart[id] ?? 0) + 1;
    });
  }

  void _removeItem(String id) {
    setState(() {
      if (_cart.containsKey(id)) {
        if (_cart[id]! > 1) {
          _cart[id] = _cart[id]! - 1;
        } else {
          _cart.remove(id);
        }
      }
    });
  }

  int get _totalItems {
    int total = 0;
    _cart.forEach((key, qty) => total += qty);
    return total;
  }

  int get _totalPrice {
    int total = 0;
    _cart.forEach((id, qty) {
      final item = madangMenuList.firstWhere((element) => element.id == id);
      total += item.price * qty;
    });
    return total;
  }

  void _goToCheckout() async {
    if (_tableNumber.isEmpty) {
      _showTableInputDialog();
      return;
    }

    // Navigasi ke CheckoutPage dan tunggu hasil jika pesanan selesai
    final bool? orderCompleted = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutPage(
          customerName: widget.customerName,
          tableNumber: _tableNumber,
          cart: Map<String, int>.from(_cart),
        ),
      ),
    );

    if (orderCompleted == true) {
      setState(() {
        _cart.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredMenu = _selectedCategory == 'Semua'
        ? madangMenuList
        : madangMenuList
            .where((item) => item.category == _selectedCategory)
            .toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF4E342E), // Coklat
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Madang Menu',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Text(
              'Halo, ${widget.customerName}',
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          // Badge Nomor Meja (Bisa diklik untuk ubah nomor meja)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ActionChip(
              backgroundColor: const Color(0xFF2E7D32), // Hijau
              side: BorderSide.none,
              avatar: const Icon(
                Icons.table_restaurant,
                color: Colors.white,
                size: 18,
              ),
              label: Text(
                _tableNumber.isEmpty ? 'Pilih Meja' : 'Meja $_tableNumber',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: _showTableInputDialog,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Kategori
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = category == _selectedCategory;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: isSelected,
                    selectedColor: const Color(0xFF2E7D32), // Hijau
                    checkmarkColor: Colors.white,
                    labelStyle: TextStyle(
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? Colors.white : const Color(0xFF4E342E),
                    ),
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                  ),
                );
              },
            ),
          ),

          // Grid Daftar Menu
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.78,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: filteredMenu.length,
              itemBuilder: (context, index) {
                final item = filteredMenu[index];
                final qty = _cart[item.id] ?? 0;

                return Card(
                  color: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          height: 68,
                          width: 68,
                          decoration: BoxDecoration(
                            color: const Color(0xFF4E342E).withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            item.icon,
                            size: 38,
                            color: const Color(0xFF4E342E),
                          ),
                        ),
                        Column(
                          children: [
                            Text(
                              item.name,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Color(0xFF4E342E),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              formatRupiah(item.price),
                              style: const TextStyle(
                                color: Color(0xFF2E7D32),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        qty == 0
                            ? SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF4E342E),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  onPressed: () => _addItem(item.id),
                                  child: const Text('Tambah'),
                                ),
                              )
                            : Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  IconButton(
                                    onPressed: () => _removeItem(item.id),
                                    icon: const Icon(
                                      Icons.remove_circle,
                                      color: Color(0xFF4E342E),
                                    ),
                                  ),
                                  Text(
                                    '$qty',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => _addItem(item.id),
                                    icon: const Icon(
                                      Icons.add_circle,
                                      color: Color(0xFF2E7D32),
                                    ),
                                  ),
                                ],
                              ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      // Bottom Bar Menuju Checkout
      bottomNavigationBar: _totalItems > 0
          ? Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32), // Hijau
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _goToCheckout,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.shopping_bag),
                        const SizedBox(width: 8),
                        Text(
                          '$_totalItems Item',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Checkout • ${formatRupiah(_totalPrice)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}