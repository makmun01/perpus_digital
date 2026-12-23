# Backend & Basis Data - Perpustakaan Digital

Direktori ini berisi implementasi **Sistem Basis Data & Backend REST API** mandiri dan konfigurasi **Firebase Cloud Firestore / Cloud Functions** untuk Aplikasi Perpustakaan Digital.

---

## 1. Menjalankan Server Backend REST API

Server backend dibuat menggunakan Dart HTTP Server mandiri (tanpa dependensi eksternal), sehingga dapat langsung dijalankan dengan Dart SDK:

```bash
# Jalankan dari folder perpustakaan_backend:
dart run bin/server.dart

# Atau dengan menentukan port custom (default 8080):
set PORT=8080 && dart run bin/server.dart
```

Output saat server aktif:
```
====================================================
📚 SERVER BACKEND PERPUSTAKAAN DIGITAL BERJALAN
🌐 URL Basis Data: http://localhost:8080
📡 Status API Health: http://localhost:8080/api/health
====================================================
```

---

## 2. Struktur Basis Data Terstruktur

File basis data persisten tersimpan di:
`perpustakaan_backend/database/perpustakaan_db.json`

Koleksi data (Collections):
- `users`: Data anggota dan staf/admin.
- `books`: Koleksi buku, nomor ISBN, stok total, dan eksemplar tersedia.
- `loans`: Transaksi sirkulasi peminjaman, jatuh tempo, dan status.
- `payments`: Rekapitulasi pembayaran QRIS, Transfer Bank, dan Tunai.
- `accessCodes`: Tiket kode akses unik (contoh: `LIB-8924-XQ`) dengan masa berlaku dan status.
- `auditLogs`: Catatan riwayat persetujuan, pengurangan stok, dan verifikasi.

---

## 3. Daftar Endpoint REST API

| Method | Endpoint | Deskripsi |
|---|---|---|
| `GET` | `/api/health` | Cek status server online |
| `POST` | `/api/auth/login` | Login anggota / admin |
| `GET` | `/api/books` | Mengambil seluruh buku (query: `q`, `category`, `only_available`) |
| `POST` | `/api/books` | Tambah buku baru ke basis data |
| `PUT` | `/api/books/:id` | Edit metadata buku |
| `DELETE` | `/api/books/:id` | Hapus buku dari katalog |
| `PUT` | `/api/books/:id/copies` | Update stok eksemplar fisik |
| `GET` | `/api/loans` | Daftar peminjaman (query: `user_id`) |
| `POST` | `/api/loans` | Ajukan pinjaman (mengurangi stok buku secara atomik) |
| `PUT` | `/api/loans/:id/return` | Catat buku kembali (memulihkan stok buku secara atomik) |
| `GET` | `/api/payments` | Daftar transaksi pembayaran |
| `POST` | `/api/payments/:id/verify` | Verifikasi admin: **Otomatis menerbitkan Kode Akses jika Lunas** |
| `POST` | `/api/access-codes/validate` | Validasi tiket & serah terima buku fisik |
| `GET` | `/api/stats` | Statistik metrik untuk Dashboard Admin |

---

## 4. Konfigurasi Produksi Firebase (PRD Bab 10 & 11)

Bila perpustakaan di-deploy ke infrastruktur Google Cloud / Firebase:
- `firebase/firestore.rules`: Aturan keamanan Firestore berbasis Role (`member`, `staff`, `admin`) dan UID.
- `firebase/firestore.indexes.json`: Pengindeksan komposit untuk query katalog dan peminjaman.
- `firebase/functions/index.js`: Cloud Functions untuk pengurangan stok atomik dan pembuatan kode akses unik acak.
