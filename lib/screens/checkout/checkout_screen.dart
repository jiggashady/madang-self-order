import 'package:flutter/material.dart';
import '../../models/menu_item.dart';

/// Halaman Checkout & Pembayaran.
/// Dibuka saat pengguna menekan tombol "Lanjut ke Checkout" di keranjang.
/// Isinya: info meja, rincian pesanan, catatan, pilihan metode bayar (QRIS / Tunai),
/// rincian biaya, dan tombol konfirmasi.
///
/// Setelah pesanan dikonfirmasi dan pengguna menekan "Selesai", halaman ini menutup
/// diri dan mengirim nilai `true` ke halaman sebelumnya. Nilai itu dipakai
/// katalog untuk mengosongkan keranjang.
class CheckoutScreen extends StatefulWidget {
  final List<CartEntry> cartItems;
  final String tableNumber;
  final int guestCount;

  const CheckoutScreen({
    super.key,
    required this.cartItems,
    required this.tableNumber,
    required this.guestCount,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  // Warna tema aplikasi Madang
  static const Color madangGreen = Color(0xFF2D5A27);
  static const Color madangBrown = Color(0xFF6D4C41);
  static const Color madangLightGreen = Color(0xFFE8F5E9);

  // Pajak restoran dalam persen. Ubah angkanya di sini kalau tarifnya berbeda.
  static const int taxPercent = 10;

  // Metode pembayaran yang sedang dipilih: 'QRIS' atau 'Tunai'
  String _selectedMethod = 'QRIS';

  // Controller untuk membaca isi kolom catatan
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    // Controller wajib dibuang saat halaman ditutup
    _noteController.dispose();
    super.dispose();
  }

  /// Jumlah porsi dari semua item
  int get _totalItems =>
      widget.cartItems.fold<int>(0, (sum, entry) => sum + entry.quantity);

  /// Subtotal: jumlah semua harga item (sudah termasuk add-ons)
  int get _subtotal =>
      widget.cartItems.fold<int>(0, (sum, entry) => sum + entry.subtotal);

  /// Pajak = subtotal x persen pajak / 100
  int get _tax => _subtotal * taxPercent ~/ 100;

  /// Total yang harus dibayar pelanggan
  int get _grandTotal => _subtotal + _tax;

  /// Menggabungkan tingkat pedas dan add-ons menjadi satu teks,
  /// contoh: "Sedang, Telur Ceplok"
  String _detailsOf(CartEntry entry) {
    final parts = <String>[
      if (entry.spiceLevel != null) entry.spiceLevel!,
      ...entry.selectedAddOns.map((addOn) => addOn.name),
    ];
    return parts.join(', ');
  }

  /// Dipanggil saat tombol konfirmasi ditekan: menampilkan popup "Pesanan Diterima".
  void _confirmOrder() {
    /// [TITIK INTEGRASI DATABASE SQLITE - CREATE]
    /// Di sini pesanan nanti disimpan ke database. Data yang sudah tersedia:
    /// widget.cartItems, widget.tableNumber, widget.guestCount,
    /// _selectedMethod, _noteController.text, dan _grandTotal.

    final isQris = _selectedMethod == 'QRIS';

    showDialog(
      context: context,
      barrierDismissible: false, // pengguna harus menekan tombol "Selesai"
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Lingkaran hijau dengan tanda centang
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: madangLightGreen,
                    child: Icon(
                      Icons.check_rounded,
                      size: 38,
                      color: madangGreen,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Pesanan Diterima!',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: madangGreen,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Pesanan untuk ${widget.tableNumber} sedang disiapkan dapur.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                  ),
                  const SizedBox(height: 14),

                  // Ringkasan singkat pesanan
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAF8F5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        _infoRow('Meja', widget.tableNumber),
                        _infoRow('Metode Bayar', isQris ? 'QRIS' : 'Tunai'),
                        _infoRow('Total Bayar', formatRupiah(_grandTotal)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Catatan sesuai metode pembayaran
                  Text(
                    isQris
                        ? 'Pembayaran QRIS kamu akan dicek oleh kasir.'
                        : 'Silakan bayar di kasir atau ke pelayan saat pesanan diantar.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: madangGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        // 1) tutup popup, 2) tutup halaman checkout dan kirim `true`
                        Navigator.pop(dialogContext);
                        Navigator.pop(context, true);
                      },
                      child: const Text(
                        'Selesai & Kembali ke Menu',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      appBar: AppBar(
        backgroundColor: madangGreen,
        foregroundColor: Colors.white,
        title: const Text(
          'Checkout',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      // Center + ConstrainedBox: isi halaman dibatasi maksimal 500 px
      // supaya tetap rapi saat dibuka di layar lebar (browser).
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            children: [
              // Bagian atas yang bisa di-scroll
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildTableCard(),
                    const SizedBox(height: 18),

                    _buildSectionTitle('Rincian Pesanan'),
                    _buildOrderList(),
                    const SizedBox(height: 18),

                    _buildSectionTitle('Catatan untuk Dapur'),
                    _buildNoteField(),
                    const SizedBox(height: 18),

                    _buildSectionTitle('Metode Pembayaran'),
                    _buildPaymentOption(
                      value: 'QRIS',
                      title: 'QRIS',
                      subtitle: 'Scan dengan e-Wallet atau M-Banking',
                      icon: Icons.qr_code_2,
                    ),
                    _buildPaymentOption(
                      value: 'Tunai',
                      title: 'Tunai',
                      subtitle: 'Bayar langsung di kasir',
                      icon: Icons.payments_outlined,
                    ),
                    // Kartu QR hanya muncul kalau QRIS dipilih
                    if (_selectedMethod == 'QRIS') _buildQrisPanel(),
                    const SizedBox(height: 18),

                    _buildSectionTitle('Rincian Biaya'),
                    _buildCostSummary(),
                  ],
                ),
              ),

              // Bagian bawah yang menempel: total + tombol konfirmasi
              _buildBottomBar(),
            ],
          ),
        ),
      ),
    );
  }

  /// Judul kecil di atas setiap bagian
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: madangGreen,
        ),
      ),
    );
  }

  /// Kartu info meja di bagian paling atas
  Widget _buildTableCard() {
    return Container(
      padding: const EdgeInsets.all(14),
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
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: madangGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.table_restaurant,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.tableNumber,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${widget.guestCount} orang',
                  style: TextStyle(fontSize: 12.5, color: Colors.grey[700]),
                ),
              ],
            ),
          ),
          // Jumlah porsi di sisi kanan
          Text(
            '$_totalItems porsi',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: madangBrown,
            ),
          ),
        ],
      ),
    );
  }

  /// Daftar semua item yang dipesan
  Widget _buildOrderList() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: widget.cartItems.map((entry) {
          final details = _detailsOf(entry);
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${entry.quantity}x ${entry.menuItem.name}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      // Detail hanya ditampilkan kalau ada isinya
                      if (details.isNotEmpty)
                        Text(
                          details,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  formatRupiah(entry.subtotal),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  /// Kolom catatan opsional
  Widget _buildNoteField() {
    return TextField(
      controller: _noteController,
      maxLines: 2,
      decoration: InputDecoration(
        hintText: 'Contoh: tanpa bawang goreng, sambal dipisah',
        hintStyle: const TextStyle(fontSize: 13),
        prefixIcon: const Icon(Icons.edit_note, color: madangBrown),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: madangGreen, width: 1.5),
        ),
      ),
    );
  }

  /// Satu pilihan metode pembayaran (kotak yang bisa diketuk)
  Widget _buildPaymentOption({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    // Apakah pilihan ini yang sedang aktif?
    final isSelected = _selectedMethod == value;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => setState(() => _selectedMethod = value),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isSelected ? madangLightGreen : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? madangGreen : Colors.grey.shade300,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: madangGreen),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                    ),
                  ],
                ),
              ),
              // Tanda pilihan: lingkaran penuh kalau dipilih, lingkaran kosong kalau tidak
              Icon(
                isSelected ? Icons.check_circle : Icons.circle_outlined,
                color: isSelected ? madangGreen : Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Kartu QRIS yang muncul saat metode QRIS dipilih
  Widget _buildQrisPanel() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          const Text(
            'Scan QRIS untuk membayar',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          // Ikon di bawah ini hanya contoh tampilan QR.
          // Nanti ganti dengan gambar QRIS asli restoran, misalnya:
          // Image.asset('assets/images/qris.png', width: 160)
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: madangBrown, width: 2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.qr_code_2, size: 150, color: madangBrown),
          ),
          const SizedBox(height: 12),
          Text(
            'Total tagihan',
            style: TextStyle(fontSize: 12, color: Colors.grey[700]),
          ),
          Text(
            formatRupiah(_grandTotal),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: madangGreen,
            ),
          ),
        ],
      ),
    );
  }

  /// Rincian biaya: subtotal, pajak, dan total
  Widget _buildCostSummary() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          _costRow('Subtotal', _subtotal),
          _costRow('Pajak Restoran ($taxPercent%)', _tax),
          const Divider(height: 20),
          _costRow('Total Pembayaran', _grandTotal, isTotal: true),
        ],
      ),
    );
  }

  /// Satu baris biaya: teks di kiri, angka rupiah di kanan
  Widget _costRow(String label, int amount, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 15 : 13.5,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            formatRupiah(amount),
            style: TextStyle(
              fontSize: isTotal ? 17 : 13.5,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
              color: isTotal ? madangGreen : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  /// Satu baris info di popup "Pesanan Diterima"
  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 13, color: Colors.grey[700]),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  /// Bar bawah yang menempel di dasar layar: total + tombol konfirmasi
  Widget _buildBottomBar() {
    final isQris = _selectedMethod == 'QRIS';

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      // SafeArea menjaga tombol tidak tertutup tepi layar HP
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Total Pembayaran',
                  style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                ),
                Text(
                  formatRupiah(_grandTotal),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: madangGreen,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 14),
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
                onPressed: _confirmOrder,
                child: Text(
                  isQris ? 'Saya Sudah Bayar' : 'Pesan & Bayar di Kasir',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}