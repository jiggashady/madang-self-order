import 'package:flutter/material.dart';
import '../../models/menu_item.dart';
import 'menu_detail_screen.dart';

class CatalogScreen extends StatefulWidget {
  final String tableNumber;
  final int guestCount;

  const CatalogScreen({
    super.key,
    this.tableNumber = 'Meja 12',
    this.guestCount = 2,
  });

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  static const Color madangGreen = Color(0xFF2D5A27);
  static const Color madangBrown = Color(0xFF6D4C41);
  static const Color madangLightGreen = Color(0xFFE8F5E9);

  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  final List<CartEntry> _cart = [];

  List<MenuItem> get _filteredMenus {
    return dummyMadangMenus.where((item) {
      final matchesCategory =
          _selectedCategory == 'Semua' || item.category == _selectedCategory;
      final matchesSearch =
          item.name.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  int get _totalItems =>
      _cart.fold<int>(0, (sum, entry) => sum + entry.quantity);

  int get _totalAmount =>
      _cart.fold<int>(0, (sum, entry) => sum + entry.subtotal);

  void _quickAdd(MenuItem item) {
    setState(() {
      final existingIndex = _cart.indexWhere((e) =>
          e.menuItem.id == item.id &&
          e.selectedAddOns.isEmpty &&
          (e.spiceLevel == null || e.spiceLevel == 'Sedang'));

      if (existingIndex != -1) {
        _cart[existingIndex].quantity++;
      } else {
        _cart.add(CartEntry(
          menuItem: item,
          quantity: 1,
          spiceLevel: item.hasSpiceOption ? 'Sedang' : null,
        ));
      }
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.name} ditambahkan ke keranjang'),
        backgroundColor: madangGreen,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _openDetail(MenuItem item) async {
    final result = await Navigator.push<CartEntry>(
      context,
      MaterialPageRoute(
        builder: (_) => MenuDetailScreen(item: item),
      ),
    );

    if (result != null) {
      setState(() {
        _cart.add(result);
      });
    }
  }

  void _showCartPreview() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Pesanan (${widget.tableNumber} • ${widget.guestCount} Org)',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: madangGreen,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() => _cart.clear());
                      Navigator.pop(context);
                    },
                    child: const Text('Hapus Semua',
                        style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
              const Divider(),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _cart.length,
                  itemBuilder: (_, idx) {
                    final entry = _cart[idx];
                    final details = <String>[
                      if (entry.spiceLevel != null) entry.spiceLevel!,
                      ...entry.selectedAddOns.map((a) => a.name),
                    ].join(', ');

                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        '${entry.quantity}x ${entry.menuItem.name}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: details.isNotEmpty ? Text(details) : null,
                      trailing: Text(
                        formatRupiah(entry.subtotal),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: madangBrown,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Sementara',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text(
                    formatRupiah(_totalAmount),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: madangGreen,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final menus = _filteredMenus;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      appBar: AppBar(
        backgroundColor: madangGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MADANG',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
                fontSize: 20,
              ),
            ),
            Text(
              'Self-Order Resto',
              style: TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: madangBrown,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.table_restaurant,
                    size: 15, color: Colors.white),
                const SizedBox(width: 6),
                Text(
                  '${widget.tableNumber} • ${widget.guestCount} Org',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
                TextField(
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: 'Cari nasi liwet, soto, ayam bakar...',
                    prefixIcon: const Icon(Icons.search, color: madangGreen),
                    filled: true,
                    fillColor: const Color(0xFFF5F3EF),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: madangCategories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, index) {
                      final cat = madangCategories[index];
                      final isSelected = _selectedCategory == cat;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: isSelected,
                        selectedColor: madangGreen,
                        backgroundColor: madangLightGreen,
                        showCheckmark: false,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : madangGreen,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedCategory = cat),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: menus.isEmpty
                ? const Center(child: Text('Hidangan tidak ditemukan'))
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.74,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: menus.length,
                    itemBuilder: (_, index) {
                      final item = menus[index];
                      return InkWell(
                        onTap: () => _openDetail(item),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(16),
                                ),
                                child: Container(
                                  height: 115,
                                  width: double.infinity,
                                  color: item.cardTint,
                                  child: Image.asset(
                                    item.imagePath,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Center(
                                        child: Icon(
                                          item.icon,
                                          size: 48,
                                          color: madangGreen,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.name,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            item.description,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                        ],
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            formatRupiah(item.price),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: madangBrown,
                                            ),
                                          ),
                                          InkWell(
                                            onTap: () => _quickAdd(item),
                                            child: Container(
                                              padding: const EdgeInsets.all(6),
                                              decoration: BoxDecoration(
                                                color: madangGreen,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: const Icon(
                                                Icons.add,
                                                color: Colors.white,
                                                size: 18,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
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

      bottomSheet: _cart.isEmpty
          ? null
          : Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              child: InkWell(
                onTap: _showCartPreview,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  decoration: BoxDecoration(
                    color: madangGreen,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.shopping_bag_outlined,
                              color: Colors.white),
                          const SizedBox(width: 10),
                          Text(
                            '$_totalItems Item di Keranjang',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${formatRupiah(_totalAmount)}  >',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}