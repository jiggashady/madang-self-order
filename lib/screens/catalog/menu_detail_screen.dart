import 'package:flutter/material.dart';
import '../../models/menu_item.dart';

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
      backgroundColor: const Color(0xFFFAF8F5),
      appBar: AppBar(
        backgroundColor: madangGreen,
        foregroundColor: Colors.white,
        title: const Text(
          'Detail Hidangan',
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
                  SizedBox(
                    width: double.infinity,
                    height: 220,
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
                                  size: 64,
                                  color: madangGreen,
                                ),
                              ),
                            );
                          },
                        ),
                        Positioned(
                          bottom: 12,
                          left: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 5),
                            decoration: BoxDecoration(
                              color: madangBrown,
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
                                color: madangBrown,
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
                                selectedColor: madangLightGreen,
                                checkmarkColor: madangGreen,
                                labelStyle: TextStyle(
                                  color: isSelected
                                      ? madangGreen
                                      : Colors.black87,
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
                            final checked =
                                _selectedAddOnIds.contains(addOn.id);
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: CheckboxListTile(
                                value: checked,
                                activeColor: madangGreen,
                                tileColor: checked
                                    ? madangLightGreen
                                    : Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  side: BorderSide(
                                    color: checked
                                        ? madangGreen
                                        : Colors.grey.shade300,
                                  ),
                                ),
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
                ],
              ),
            ),
          ),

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
                          icon: const Icon(Icons.add, color: madangGreen),
                          onPressed: () => setState(() => _quantity++),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: madangGreen,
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