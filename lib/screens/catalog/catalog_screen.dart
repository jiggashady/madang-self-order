import 'package:flutter/material.dart';

import '../../models/menu_item.dart';
import 'menu_detail_screen.dart';
import '../checkout/checkout_screen.dart';

/// Halaman Katalog Menu (Bagian 2 - Catalog & Menu Selection).
/// Menampilkan daftar hidangan Nusantara berdasarkan sesi meja pengguna,
/// dilengkapi fitur pencarian, filter kategori, kustomisasi item, dan keranjang sementara.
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
  // Palet warna utama tema aplikasi Madang
  static const Color madangGreen = Color(0xFF2D5A27);
  static const Color madangBrown = Color(0xFF6D4C41);
  static const Color madangLightGreen = Color(0xFFE8F5E9);

  // State untuk menyimpan kategori aktif, kata kunci pencarian, dan daftar keranjang
  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  final List<CartEntry> _cart = [];

  /// [TITIK INTEGRASI DATABASE SQLITE - READ]
  /// Menyaring daftar hidangan berdasarkan kategori dan kata kunci pencarian.
  /// Saat integrasi SQLite aktif, sumber data `dummyMadangMenus` pada bagian ini
  /// digantikan oleh hasil query `DatabaseHelper.instance.getMenus()` dari tabel `menus`.
  List<MenuItem> get _filteredMenus {
    return dummyMadangMenus.where((item) {
      final matchesCategory =
          _selectedCategory == 'Semua' || item.category == _selectedCategory;
      final matchesSearch = item.name.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      return matchesCategory && matchesSearch;
    }).toList();
  }

  /// Menghitung total jumlah porsi seluruh item di dalam keranjang
  int get _totalItems =>
      _cart.fold<int>(0, (sum, entry) => sum + entry.quantity);

  /// Menghitung total harga sementara seluruh item beserta add-ons
  int get _totalAmount =>
      _cart.fold<int>(0, (sum, entry) => sum + entry.subtotal);

  /// Memeriksa apakah dua item keranjang memiliki ID menu, tingkat kepedasan,
  /// dan daftar add-ons yang persis sama agar kuantitasnya bisa digabung.
  bool _isSameCustomization(CartEntry a, CartEntry b) {
    if (a.menuItem.id != b.menuItem.id) return false;
    if (a.spiceLevel != b.spiceLevel) return false;
    if (a.selectedAddOns.length != b.selectedAddOns.length) return false;

    final aIds = a.selectedAddOns.map((e) => e.id).toSet();
    final bIds = b.selectedAddOns.map((e) => e.id).toSet();
    return aIds.length == bIds.length && aIds.containsAll(bIds);
  }

  /// Satu fungsi terpadu saat pengguna mengetuk kartu menu maupun tombol `+`.
  /// Membuka popup dialog detail & add-ons di tengah layar agar pelanggan selalu
  /// melihat opsi kustomisasi sebelum item dimasukkan ke keranjang.
  Future<void> _openDetail(MenuItem item) async {
    final result = await showDialog<CartEntry>(
      context: context,
      builder: (_) => MenuDetailScreen(item: item),
    );

    if (result != null) {
      setState(() {
        final existingIndex = _cart.indexWhere(
          (entry) => _isSameCustomization(entry, result),
        );

        if (existingIndex != -1) {
          // Gabungkan kuantitas jika menu & kustomisasinya persis sama
          _cart[existingIndex].quantity += result.quantity;
        } else {
          _cart.add(result);
        }
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${result.quantity}x ${item.name} masuk keranjang'),
          backgroundColor: madangGreen,
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  /// Menampilkan ringkasan keranjang sementara dalam bentuk Dialog terpusat (lebar maks 500px).
  /// Dilengkapi kontrol ubah kuantitas (- / +) per item dan tombol menuju halaman Checkout.
  void _showCartPreview() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: const Color(0xFFFAF8F5),
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 24,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 500,
                  maxHeight: MediaQuery.of(context).size.height * 0.82,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header dialog: Informasi meja, tombol kosongkan keranjang, & tombol tutup
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Pesanan (${widget.tableNumber} • ${widget.guestCount} Org)',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: madangGreen,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              setState(() => _cart.clear());
                              Navigator.pop(dialogContext);
                            },
                            child: const Text(
                              'Hapus Semua',
                              style: TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 20),
                            tooltip: 'Tutup',
                            onPressed: () => Navigator.pop(dialogContext),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),

                    // Daftar item pesanan lengkap dengan kontrol kuantitas (- / +)
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        itemCount: _cart.length,
                        separatorBuilder: (_, __) => const Divider(height: 14),
                        itemBuilder: (_, idx) {
                          final entry = _cart[idx];
                          final details = <String>[
                            if (entry.spiceLevel != null) entry.spiceLevel!,
                            ...entry.selectedAddOns.map((a) => a.name),
                          ].join(', ');

                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      entry.menuItem.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14.5,
                                      ),
                                    ),
                                    if (details.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        details,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[700],
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 4),
                                    Text(
                                      formatRupiah(entry.subtotal),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13.5,
                                        color: madangBrown,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              // Tombol pengatur jumlah porsi (- / +) per item
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        setDialogState(() {
                                          if (entry.quantity > 1) {
                                            entry.quantity--;
                                          } else {
                                            _cart.removeAt(idx);
                                          }
                                        });
                                        setState(() {});
                                        if (_cart.isEmpty) {
                                          Navigator.pop(dialogContext);
                                        }
                                      },
                                      borderRadius: BorderRadius.circular(8),
                                      child: Padding(
                                        padding: const EdgeInsets.all(6),
                                        child: Icon(
                                          entry.quantity > 1
                                              ? Icons.remove
                                              : Icons.delete_outline,
                                          size: 16,
                                          color: entry.quantity > 1
                                              ? Colors.black87
                                              : Colors.red,
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      child: Text(
                                        '${entry.quantity}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () {
                                        setDialogState(() {
                                          entry.quantity++;
                                        });
                                        setState(() {});
                                      },
                                      borderRadius: BorderRadius.circular(8),
                                      child: const Padding(
                                        padding: EdgeInsets.all(6),
                                        child: Icon(
                                          Icons.add,
                                          size: 16,
                                          color: madangGreen,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),

                    // Footer dialog: Total sementara & tombol lanjut ke Checkout
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(20),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 8,
                            offset: const Offset(0, -2),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total Sementara',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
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
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: madangGreen,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 13,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),

                              /// [TITIK SAMBUNG HALAMAN CHECKOUT - TERHUBUNG]
                              /// Mengirim data keranjang (_cart), nomor meja, dan jumlah tamu ke CheckoutScreen,
                              /// lalu mengosongkan keranjang jika pesanan telah dikonfirmasi (orderDone == true).
                              onPressed: () async {
                                // Tutup popup keranjang, lalu buka halaman checkout
                                Navigator.pop(dialogContext);
                                final orderDone = await Navigator.push<bool>(
                                  this.context,
                                  MaterialPageRoute(
                                    builder: (_) => CheckoutScreen(
                                      cartItems: _cart,
                                      tableNumber: widget.tableNumber,
                                      guestCount: widget.guestCount,
                                    ),
                                  ),
                                );

                                // Kalau pesanan sudah dikonfirmasi, kosongkan keranjang
                                if (orderDone == true && mounted) {
                                  setState(() => _cart.clear());
                                }
                              },
                              child: const Text(
                                'Lanjut ke Checkout',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final menus = _filteredMenus;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      // AppBar menampilkan identitas Madang dan badge sesi meja pelanggan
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
                fontSize: 19,
              ),
            ),
            Text(
              'Self-Order Resto',
              style: TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: madangBrown,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.table_restaurant,
                  size: 14,
                  color: Colors.white,
                ),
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
          // Bagian atas: Kolom pencarian menu & pilihan chip kategori
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Column(
              children: [
                TextField(
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: 'Cari nasi liwet, soto, ayam bakar...',
                    hintStyle: const TextStyle(fontSize: 13),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: madangGreen,
                      size: 20,
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF5F3EF),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 34,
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
                        visualDensity: VisualDensity.compact,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : madangGreen,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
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

          // Daftar Grid Katalog Menu dengan ukuran ringkas & proporsional di semua layar
          Expanded(
            child: menus.isEmpty
                ? const Center(child: Text('Hidangan tidak ditemukan'))
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 210,
                          mainAxisExtent: 215,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    itemCount: menus.length,
                    itemBuilder: (_, index) {
                      final item = menus[index];
                      return InkWell(
                        // Mengetuk kartu maupun tombol `+` membuka dialog detail & add-ons
                        onTap: () => _openDetail(item),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Gambar atau ikon ilustrasi hidangan
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(14),
                                ),
                                child: Container(
                                  height: 100,
                                  width: double.infinity,
                                  color: item.cardTint,
                                  child: Image.asset(
                                    item.imagePath,
                                    fit: BoxFit.cover,
                                    cacheWidth: 400,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Center(
                                        child: Icon(
                                          item.icon,
                                          size: 38,
                                          color: madangGreen,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              // Informasi ringkas: Nama menu, harga, dan tombol buka kustomisasi
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        item.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13.5,
                                          height: 1.25,
                                        ),
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            formatRupiah(item.price),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13.5,
                                              color: madangBrown,
                                            ),
                                          ),
                                          InkWell(
                                            onTap: () => _openDetail(item),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            child: Container(
                                              padding: const EdgeInsets.all(5),
                                              decoration: BoxDecoration(
                                                color: madangGreen,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: const Icon(
                                                Icons.add,
                                                color: Colors.white,
                                                size: 16,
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

      // Ditempatkan pada bottomNavigationBar agar tidak tertumpuk oleh SnackBar
      bottomNavigationBar: _cart.isEmpty
          ? null
          : SafeArea(
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: InkWell(
                  onTap: _showCartPreview,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: madangGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.shopping_bag_outlined,
                              color: Colors.white,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '$_totalItems Item di Keranjang',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${formatRupiah(_totalAmount)}  >',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}