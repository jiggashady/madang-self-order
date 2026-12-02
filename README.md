# MADANG — QR Table Food Order App

**Madang** adalah aplikasi *frontend* pemesanan makanan dan minuman berbasis **QR Table** yang dibangun menggunakan **Flutter** (tanpa *state management* pihak ketiga). Aplikasi ini dirancang untuk memudahkan pelanggan memesan hidangan langsung dari meja restoran, mulai dari autentikasi akun hingga proses pembayaran menggunakan **QRIS** maupun **Tunai**.

---

## Palet Warna & Desain Antarmuka

Aplikasi ini mengusung tema warna hangat dan alami yang merepresentasikan kuliner Nusantara:

| Warna | Kode Hex | Penggunaan Utama |
| :--- | :--- | :--- |
| **Coklat Tua** | `#4E342E` | *AppBar*, judul utama, tombol sekunder, dan ikon menu |
| **Hijau Segar** | `#2E7D32` | Tombol aksi utama (*CTA*), indikator meja, harga, dan konfirmasi |
| **Krem Hangat** | `#FAF8F5` | Latar belakang utama (*scaffold background*) |
| **Putih Bersih** | `#FFFFFF` | Kartu menu (*Card*), *dialog*, dan ringkasan pembayaran |

---

## Fitur Utama

1. **Landing Page**
   - Halaman sambutan dengan identitas visual **Madang** dan ilustrasi pemindaian QR.
   - Opsi fleksibel bagi pengguna untuk **Masuk / Daftar Akun** atau langsung memesan sebagai **Tamu (*Guest*)**.
2. **Autentikasi (Login & Register)**
   - Formulir terpadu dengan fitur peralihan cepat (*toggle*) antara mode **Masuk** dan **Daftar Akun**.
   - Dilengkapi validasi input bawaan (`Form` & `TextFormField`) untuk memastikan format email valid, nama tidak kosong, dan panjang kata sandi minimal 6 karakter.
3. **Manajemen Nomor Meja**
   - *Popup dialog* otomatis saat pengguna memasuki halaman menu untuk memasukkan nomor meja sesuai stiker QR.
   - *ActionChip* interaktif di bagian *AppBar* yang memungkinkan pengguna mengubah nomor meja kapan saja.
4. **Katalog Menu & Keranjang Belanja**
   - Filter kategori dinamis (`Semua`, `Makanan Berat`, `Camilan`, `Minuman`) menggunakan `ChoiceChip`.
   - Tata letak kartu menu responsif 2 kolom (`GridView.builder`) dengan kontrol penambahan (`+`) dan pengurangan (`-`) jumlah item secara langsung.
   - *Floating Bottom Bar* otomatis yang menampilkan total item dan estimasi harga sementara.
5. **Checkout & Pembayaran (QRIS / Tunai)**
   - Rincian item pesanan lengkap dengan kalkulasi otomatis **Subtotal**, **Pajak Restoran (10%)**, dan **Total Pembayaran**.
   - Kolom catatan tambahan untuk dapur (misalnya: tingkat kepedasan atau permintaan khusus).
   - Pilihan metode pembayaran **QRIS** (menampilkan simulasi kode QR dan total tagihan) serta **Tunai** (pembayaran di kasir) lengkap dengan struk konfirmasi akhir.

---

## Struktur Proyek

Kode sumber diorganisasikan secara modular di dalam folder `lib/` agar mudah dibaca, dipelihara, dan dikembangkan lebih lanjut:

```text
madang_app/
├── lib/
│   ├── main.dart            # Konfigurasi tema (Coklat & Hijau) dan entry point aplikasi
│   ├── menu_item.dart       # Model data MenuItem, daftar menu dummy, dan helper format Rupiah
│   ├── landing_page.dart    # Halaman awal (opsi login/register atau lanjut sebagai tamu)
│   ├── auth_page.dart       # Halaman form Login & Register beserta validasi input
│   ├── menu_page.dart       # Halaman utama (dialog nomor meja, filter kategori, & grid menu)
│   └── checkout_page.dart   # Halaman rincian pesanan, catatan, metode bayar, & struk
├── pubspec.yaml             # Konfigurasi dependensi dan aset proyek Flutter
└── README.md                # Dokumentasi proyek
```

---

## Alur Penggunaan Aplikasi

```text
[Landing Page]
   ├──► [Auth Page (Login / Register)] ──┐
   └──► [Lanjut Sebagai Tamu] ───────────┼──► [Menu Page]
                                                ├── 1. Input Nomor Meja (Wajib)
                                                ├── 2. Pilih Kategori & Tambah Item ke Keranjang
                                                └── 3. Klik Checkout
                                                         │
                                                         ▼
                                                 [Checkout Page]
                                                   ├── Cek Rincian & Pajak (10%)
                                                   ├── Isi Catatan Pesanan (Opsional)
                                                   ├── Pilih Metode Bayar (QRIS / Tunai)
                                                   └── Konfirmasi & Struk Berhasil
```

---

## Teknologi yang Digunakan

- **Framework:** Flutter SDK (Material 3)
- **Bahasa Pemrograman:** Dart
- **Arsitektur & State Management:** (`StatefulWidget`, `setState`, `Navigator.push`) tanpa *library* eksternal.

---

## Cara Menjalankan Proyek

Pastikan **Flutter SDK** sudah terinstal di perangkatmu. Ikuti langkah-langkah berikut untuk menjalankan aplikasi secara lokal:

1. **Clone repositori ini:**
   ```bash
   git clone https://github.com/limmi26/food_order.git
   cd food_order
   ```

2. **Unduh dependensi bawaan Flutter:**
   ```bash
   flutter pub get
   ```

3. **Jalankan aplikasi:**
   - Untuk menjalankan di **Google Chrome (Web)**:
     ```bash
     flutter run -d chrome
     ```
   - Untuk menjalankan di **Emulator Android / Perangkat Fisik**:
     ```bash
     flutter run
     ```

---

## Catatan Pengembangan Selanjutnya

Proyek ini merupakan prototipe *frontend* dasar. Beberapa pengembangan yang dapat ditambahkan ke depannya meliputi:
- Integrasi *backend* dan *database* (menggunakan SQLite) untuk menyimpan riwayat transaksi dan akun pengguna secara permanen.
- Pemindaian kode QR meja secara langsung menggunakan kamera perangkat.
- Halaman riwayat pesanan dan status proses masak di dapur secara *real-time*.