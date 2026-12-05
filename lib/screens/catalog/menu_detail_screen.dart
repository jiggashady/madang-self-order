import 'package:flutter/material.dart';
import '../../models/menu_item.dart';

/// Popup Dialog Detail & Kustomisasi Menu.
/// Ditampilkan di tengah layar ketika pengguna mengetuk kartu menu di katalog,
/// memungkinkan pengaturan tingkat kepedasan, tambahan (add-ons), dan jumlah porsi.
class MenuDetailScreen extends StatefulWidget {
  final MenuItem item;

  const MenuDetailScreen({super.key, required this.item});

  @override
  State<MenuDetailScreen> createState() => _MenuDetailScreenState();
}

class _MenuDetailScreenState extends State<MenuDetailScreen> {
  static const Color madangGreen = Color(0xFF2D5A27);
  static const Color madangBrown = Color(0xFF6D4C41);
  static const Color madangLightGreen = Color(0xFFE8F5E9);

  // State kustomisasi pesanan pada dialog
  int _quantity = 1;
  String _selectedSpice = 'Sedang';
  final Set<String> _selectedAddOnIds = {};

  final List<String> _spiceLevels = ['Tidak Pedas', 'Sedang', 'Pedas'];

  /// Mengambil daftar objek AddOn yang dicentang oleh pengguna
  List<AddOn> get _chosenAddOns {
    return widget.item.availableAddOns
        .where((ao) => _selectedAddOnIds.contains(ao.id))
        .toList();
  }

  /// Menghitung total harga item secara dinamis: (harga dasar + add-ons) x jumlah porsi
  int get _totalPrice {
    final addOnTotal = _chosenAddOns.fold<int>(0, (sum, ao) => sum + ao.price);
    return (widget.item.price + addOnTotal) * _quantity;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFFFAF8F5),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: ConstrainedBox(
        // Membatasi lebar maksimal dialog agar tetap proporsional di tengah layar
        constraints: BoxConstraints(
          maxWidth: 400,
          maxHeight: MediaQuery.of(context).size.height * 0.82,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Bagian atas dialog: Gambar hidangan, badge kategori, dan tombol tutup (X)
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
              child: SizedBox(
                width: double.infinity,
                height: 145,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      widget.item.imagePath,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: widget.item.cardTint,
                          child: Center(
                            child: Icon(
                              widget.item.icon,
                              size: 48,
                              color: madangGreen,
                            ),
                          ),
                        );
                      },
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: InkWell(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.55),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 10,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: madangBrown,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          widget.item.category,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bagian tengah dialog (dapat di-scroll): Nama, deskripsi, level pedas, & add-ons
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            widget.item.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E1E1E),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          formatRupiah(widget.item.price),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: madangBrown,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.item.description,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.4,
                        color: Colors.grey[700],
                      ),
                    ),

                    // Opsi tingkat kepedasan (hanya muncul jika menu memiliki opsi pedas)
                    if (widget.item.hasSpiceOption) ...[
                      const Divider(height: 24),
                      const Text(
                        'Tingkat Kepedasan',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: _spiceLevels.map((level) {
                          final isSelected = _selectedSpice == level;
                          return ChoiceChip(
                            label: Text(level),
                            selected: isSelected,
                            selectedColor: madangLightGreen,
                            checkmarkColor: madangGreen,
                            visualDensity: VisualDensity.compact,
                            labelStyle: TextStyle(
                              fontSize: 12,
                              color: isSelected ? madangGreen : Colors.black87,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                            side: BorderSide(
                              color: isSelected
                                  ? madangGreen
                                  : Colors.grey.shade300,
                            ),
                            onSelected: (_) {
                              setState(() => _selectedSpice = level);
                            },
                          );
                        }).toList(),
                      ),
                    ],

                    // Daftar pilihan tambahan lauk / topping (Add-ons)
                    if (widget.item.availableAddOns.isNotEmpty) ...[
                      const Divider(height: 24),
                      const Text(
                        'Tambahan (Add-ons)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...widget.item.availableAddOns.map((addOn) {
                        final checked = _selectedAddOnIds.contains(addOn.id);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: CheckboxListTile(
                            value: checked,
                            dense: true,
                            activeColor: madangGreen,
                            tileColor:
                                checked ? madangLightGreen : Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(
                                color: checked
                                    ? madangGreen
                                    : Colors.grey.shade300,
                              ),
                            ),
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 10),
                            title: Text(
                              addOn.name,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            subtitle: Text(
                              addOn.price == 0
                                  ? 'Gratis'
                                  : '+ ${formatRupiah(addOn.price)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: addOn.price == 0
                                    ? madangGreen
                                    : madangBrown,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onChanged: (val) {
                              setState(() {
                                if (val == true) {
                                  _selectedAddOnIds.add(addOn.id);
                                } else {
                                  _selectedAddOnIds.remove(addOn.id);
                                }
                              });
                            },
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ),

            // Bagian bawah dialog: Pengatur jumlah porsi (- / +) & tombol konfirmasi tambah
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove, size: 18),
                          constraints: const BoxConstraints(
                              minWidth: 34, minHeight: 34),
                          padding: EdgeInsets.zero,
                          onPressed: _quantity > 1
                              ? () => setState(() => _quantity--)
                              : null,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            '$_quantity',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add,
                              size: 18, color: madangGreen),
                          constraints: const BoxConstraints(
                              minWidth: 34, minHeight: 34),
                          padding: EdgeInsets.zero,
                          onPressed: () => setState(() => _quantity++),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: madangGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      // Mengembalikan objek CartEntry ke CatalogScreen saat tombol ditekan
                      onPressed: () {
                        final entry = CartEntry(
                          menuItem: widget.item,
                          quantity: _quantity,
                          spiceLevel: widget.item.hasSpiceOption
                              ? _selectedSpice
                              : null,
                          selectedAddOns: _chosenAddOns,
                        );
                        Navigator.pop(context, entry);
                      },
                      child: Text(
                        'Tambah • ${formatRupiah(_totalPrice)}',
                        style: const TextStyle(
                          fontSize: 13.5,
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
  }
}