import 'package:flutter/material.dart';
import 'menu_item.dart';

class CheckoutPage extends StatefulWidget {
  final String customerName;
  final String tableNumber;
  final Map<String, int> cart;

  const CheckoutPage({
    super.key,
    required this.customerName,
    required this.tableNumber,
    required this.cart,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  String _paymentMethod = 'QRIS'; // Default: QRIS atau Tunai
  final TextEditingController _noteController = TextEditingController();

  int get _subtotal {
    int total = 0;
    widget.cart.forEach((id, qty) {
      final item = madangMenuList.firstWhere((e) => e.id == id);
      total += item.price * qty;
    });
    return total;
  }

  int get _tax => (_subtotal * 0.1).round(); // Pajak Resto 10%
  int get _grandTotal => _subtotal + _tax;

  void _processPayment() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Column(
            children: [
              Icon(
                Icons.check_circle,
                color: Color(0xFF2E7D32),
                size: 64,
              ),
              SizedBox(height: 12),
              Text(
                'Pesanan Diterima!',
                style: TextStyle(
                  color: Color(0xFF4E342E),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Terima kasih, ${widget.customerName}!\nPesanan untuk Meja ${widget.tableNumber} sedang disiapkan dapur.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAF8F5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Metode Bayar:'),
                        Text(
                          _paymentMethod,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Bayar:'),
                        Text(
                          formatRupiah(_grandTotal),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (_paymentMethod == 'Tunai') ...[
                const SizedBox(height: 12),
                const Text(
                  '*Silakan lakukan pembayaran tunai di kasir atau saat pesanan diantar.',
                  style: TextStyle(fontSize: 12, color: Colors.brown),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Navigator.pop(context); // Tutup dialog
                  Navigator.pop(context, true); // Kembali ke MenuPage & reset cart
                },
                child: const Text('Selesai & Kembali ke Menu'),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF4E342E),
        foregroundColor: Colors.white,
        title: const Text('Checkout & Pembayaran'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info Pelanggan & Nomor Meja
            Card(
              color: Colors.white,
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF2E7D32),
                  child: Icon(Icons.table_restaurant, color: Colors.white),
                ),
                title: Text(
                  'Meja Nomor ${widget.tableNumber}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4E342E),
                  ),
                ),
                subtitle: Text('Pemesan: ${widget.customerName}'),
              ),
            ),
            const SizedBox(height: 16),

            // Daftar Item Pesanan
            const Text(
              'Rincian Pesanan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF4E342E),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: widget.cart.entries.map((entry) {
                    final item =
                        madangMenuList.firstWhere((e) => e.id == entry.key);
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${entry.value}x ${item.name}',
                              style: const TextStyle(fontSize: 15),
                            ),
                          ),
                          Text(
                            formatRupiah(item.price * entry.value),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Catatan Tambahan
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                labelText: 'Catatan Pesanan (Opsional)',
                hintText: 'Contoh: Tidak pedas, es dipisah...',
                prefixIcon: const Icon(Icons.edit_note),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Pilihan Metode Pembayaran (QRIS / Tunai)
            const Text(
              'Metode Pembayaran',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF4E342E),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              color: Colors.white,
              child: Column(
                children: [
                  RadioListTile<String>(
                    activeColor: const Color(0xFF2E7D32),
                    title: const Row(
                      children: [
                        Icon(Icons.qr_code_2, color: Color(0xFF2E7D32)),
                        SizedBox(width: 8),
                        Text(
                          'QRIS (Scan Langsung)',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    subtitle: const Text('Bayar instan via e-Wallet / M-Banking'),
                    value: 'QRIS',
                    groupValue: _paymentMethod,
                    onChanged: (value) {
                      setState(() {
                        _paymentMethod = value!;
                      });
                    },
                  ),
                  const Divider(height: 1),
                  RadioListTile<String>(
                    activeColor: const Color(0xFF4E342E),
                    title: const Row(
                      children: [
                        Icon(Icons.payments_outlined, color: Color(0xFF4E342E)),
                        SizedBox(width: 8),
                        Text(
                          'Tunai (Cash)',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    subtitle: const Text('Bayar tunai di kasir'),
                    value: 'Tunai',
                    groupValue: _paymentMethod,
                    onChanged: (value) {
                      setState(() {
                        _paymentMethod = value!;
                      });
                    },
                  ),
                ],
              ),
            ),

            // Tampilan Simulasi Kode QR jika memilih QRIS
            if (_paymentMethod == 'QRIS') ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFF2E7D32),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  children: [
                    const Text(
                      'QRIS MADANG RESTO',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF4E342E),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Icon(
                      Icons.qr_code_2,
                      size: 140,
                      color: Color(0xFF4E342E),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Total Tagihan: ${formatRupiah(_grandTotal)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),

            // Ringkasan Total Biaya
            Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Subtotal'),
                        Text(formatRupiah(_subtotal)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Pajak Resto (10%)'),
                        Text(formatRupiah(_tax)),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Pembayaran',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF4E342E),
                          ),
                        ),
                        Text(
                          formatRupiah(_grandTotal),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Tombol Konfirmasi Bayar
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _processPayment,
                child: Text(
                  _paymentMethod == 'QRIS'
                      ? 'Saya Sudah Bayar QRIS'
                      : 'Konfirmasi Pesanan Tunai',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}