import 'package:flutter/material.dart';
import '../../models/menu_item.dart';

class MenuDetailScreen extends StatefulWidget {
  final MenuItem item;

  const MenuDetailScreen({super.key, required this.item});

  @override
  State<MenuDetailScreen> createState() => _MenuDetailScreenState();
}

class _MenuDetailScreenState extends State<MenuDetailScreen> {
  static const Color solariaPurple = Color(0xFF5E2A84);
  static const Color solariaLavender = Color(0xFFF3E5F5);

  int _quantity = 1;
  String _selectedSpice = 'Sedang';
  final Set<String> _selectedAddOnIds = {};

  final List<String> _spiceLevels = ['Tidak Pedas', 'Sedang', 'Pedas'];

  List<AddOn> get _chosenAddOns {
    return widget.item.availableAddOns
        .where((ao) => _selectedAddOnIds.contains(ao.id))
        .toList();
  }

  int get _totalPrice {
    final addOnTotal = _chosenAddOns.fold<int>(0, (sum, ao) => sum + ao.price);
    return (widget.item.price + addOnTotal) * _quantity;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: solariaPurple,
        foregroundColor: Colors.white,
        title: const Text(
          'Detail Menu',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Banner Visual Produk
                  Container(
                    width: double.infinity,
                    height: 200,
                    color: widget.item.cardTint,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 44,
                          backgroundColor: Colors.white,
                          child: Icon(
                            widget.item.icon,
                            size: 46,
                            color: solariaPurple,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: solariaPurple,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            widget.item.category,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(18),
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
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E1E1E),
                                ),
                              ),
                            ),
                            Text(
                              formatRupiah(widget.item.price),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: solariaPurple,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          widget.item.description,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: Colors.grey[700],
                          ),
                        ),

                        // Opsi Tingkat Kepedasan
                        if (widget.item.hasSpiceOption) ...[
                          const Divider(height: 32),
                          const Text(
                            'Pilih Tingkat Kepedasan',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            children: _spiceLevels.map((level) {
                              final isSelected = _selectedSpice == level;
                              return ChoiceChip(
                                label: Text(level),
                                selected: isSelected,
                                selectedColor: solariaLavender,
                                checkmarkColor: solariaPurple,
                                labelStyle: TextStyle(
                                  color: isSelected
                                      ? solariaPurple
                                      : Colors.black87,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                                side: BorderSide(
                                  color: isSelected
                                      ? solariaPurple
                                      : Colors.grey.shade300,
                                ),
                                onSelected: (_) {
                                  setState(() => _selectedSpice = level);
                                },
                              );
                            }).toList(),
                          ),
                        ],

                        // Opsi Add-ons / Extras
                        if (widget.item.availableAddOns.isNotEmpty) ...[
                          const Divider(height: 32),
                          const Text(
                            'Tambahan (Add-ons)',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...widget.item.availableAddOns.map((addOn) {
                            final checked = _selectedAddOnIds.contains(addOn.id);
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                color: checked
                                    ? solariaLavender
                                    : const Color(0xFFF8F9FA),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: checked
                                      ? solariaPurple
                                      : Colors.grey.shade300,
                                ),
                              ),
                              child: CheckboxListTile(
                                value: checked,
                                activeColor: solariaPurple,
                                contentPadding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                title: Text(
                                  addOn.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w500),
                                ),
                                subtitle: Text(
                                  addOn.price == 0
                                      ? 'Gratis'
                                      : '+ ${formatRupiah(addOn.price)}',
                                  style: TextStyle(
                                    color: addOn.price == 0
                                        ? Colors.green[700]
                                        : solariaPurple,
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
                ],
              ),
            ),
          ),

          // Sticky Bottom Action Bar (Qty + Add to Cart)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: SafeArea(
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
                          icon: const Icon(Icons.remove),
                          onPressed: _quantity > 1
                              ? () => setState(() => _quantity--)
                              : null,
                        ),
                        Text(
                          '$_quantity',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add, color: solariaPurple),
                          onPressed: () => setState(() => _quantity++),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: solariaPurple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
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
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}