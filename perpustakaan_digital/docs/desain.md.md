# DESIGN DOCUMENT
## Aplikasi Perpustakaan Digital

**Versi:** 1.0  
**Status:** Draft rancangan teknis dan UI/UX  
**Tanggal:** 6 November 2026  
**Platform:** Android (Flutter) dan Web Admin  
**Backend:** Firebase

---

## 1. Tujuan Dokumen

Dokumen ini menjelaskan rancangan pengalaman pengguna, arsitektur aplikasi, modul, alur proses, struktur data, keamanan, dan strategi pengujian untuk Aplikasi Perpustakaan Digital. Dokumen menjadi acuan implementasi agar pengembangan aplikasi anggota dan dashboard pengelola berjalan konsisten.

## 2. Prinsip Desain

1. **Sederhana:** Anggota dapat menemukan buku dan mengajukan pinjaman dengan langkah sesingkat mungkin.
2. **Jelas:** Status buku, pinjaman, pembayaran, dan kode akses selalu ditampilkan dengan label yang mudah dipahami.
3. **Konsisten:** Komponen, warna status, navigasi, dan pola interaksi digunakan secara seragam.
4. **Aman:** Data pribadi dan transaksi hanya dapat diakses sesuai hak pengguna.
5. **Responsif:** Aplikasi Android nyaman digunakan pada layar kecil; dashboard menyesuaikan desktop dan tablet.
6. **Terukur:** Aktivitas penting dicatat agar masalah transaksi dapat ditelusuri.

## 3. Arah Visual dan Design System

### 3.1 Karakter Visual
Tampilan modern, bersih, tenang, dan berorientasi pada keterbacaan. Hindari dekorasi berlebihan agar sampul dan informasi buku menjadi fokus.

### 3.2 Palet Warna Rekomendasi

| Token | Warna | Penggunaan |
|---|---|---|
| Primary | `#245B4A` | Tombol utama, navigasi aktif |
| Primary Dark | `#173F34` | Header dan penekanan |
| Secondary | `#D9A441` | Aksen, penanda pilihan |
| Background | `#F7F8F6` | Latar halaman |
| Surface | `#FFFFFF` | Kartu dan dialog |
| Text Primary | `#202824` | Teks utama |
| Text Secondary | `#68736D` | Teks pendukung |
| Success | `#23845B` | Lunas, tersedia, berhasil |
| Warning | `#B7791F` | Menunggu, mendekati jatuh tempo |
| Danger | `#C2413B` | Ditolak, terlambat, gagal |
| Border | `#E2E8E4` | Garis pemisah dan batas kartu |

Warna status harus tetap disertai teks atau ikon, bukan dibedakan berdasarkan warna saja.

### 3.3 Tipografi
- Gunakan font sans-serif seperti Inter atau Roboto.
- Judul halaman: 22–28 px, semibold.
- Judul kartu: 16–18 px, semibold.
- Isi: 14–16 px.
- Caption/metadata: 12–13 px.
- Jaga kontras dan jarak antarbaris agar mudah dibaca.

### 3.4 Komponen UI
- Primary button dan secondary button.
- Search field.
- Category chips.
- Book card.
- Availability badge.
- Loan status badge.
- Input field dan dropdown.
- Date/duration selector.
- Payment method tile.
- Confirmation dialog.
- Empty state, loading state, dan error state.
- Data table dan filter pada dashboard admin.

## 4. Arsitektur Sistem

### 4.1 Gambaran Arsitektur

```mermaid
flowchart TB
    A[Anggota Android - Flutter] -->|HTTPS / Firebase SDK| B[Firebase]
    C[Admin Web Dashboard] -->|HTTPS / Firebase SDK| B
    B --> D[Firebase Authentication]
    B --> E[Cloud Firestore]
    B --> F[Firebase Storage]
    B --> G[Cloud Functions]
    G --> E
    G --> H[Firebase Cloud Messaging]
    H --> A
```

### 4.2 Tanggung Jawab Komponen

| Komponen | Tanggung jawab |
|---|---|
| Flutter Android | UI anggota, katalog, pengajuan pinjaman, pembayaran, riwayat, kode akses |
| Web Admin | Pengelolaan buku, anggota, transaksi, pembayaran, pengembalian, laporan |
| Firebase Authentication | Identitas pengguna dan sesi login |
| Cloud Firestore | Penyimpanan data operasional |
| Firebase Storage | Sampul buku dan bukti pembayaran bila diperlukan |
| Cloud Functions | Validasi transaksi, hitung biaya, buat kode akses, perubahan stok, notifikasi |
| Firebase Cloud Messaging | Pengiriman notifikasi status dan pengingat |

Operasi sensitif seperti persetujuan pinjaman, perubahan stok, verifikasi pembayaran, dan penerbitan kode sebaiknya dijalankan melalui backend tepercaya, bukan langsung dari aplikasi klien.

## 5. Struktur Modul Aplikasi

### 5.1 Aplikasi Anggota
1. Splash dan onboarding.
2. Login/registrasi.
3. Beranda.
4. Katalog buku.
5. Pencarian dan filter.
6. Detail buku.
7. Form pengajuan pinjaman.
8. Ringkasan pinjaman.
9. Pembayaran dan status verifikasi.
10. Kode akses.
11. Riwayat pinjaman.
12. Profil dan pengaturan.

### 5.2 Dashboard Admin
1. Login admin.
2. Dashboard ringkasan.
3. Manajemen buku.
4. Manajemen kategori.
5. Manajemen anggota.
6. Permintaan peminjaman.
7. Verifikasi pembayaran.
8. Validasi kode akses.
9. Pengembalian buku.
10. Pengaturan durasi dan denda.
11. Laporan.
12. Manajemen akun petugas dan audit log.

## 6. Rancangan Navigasi

### 6.1 Navigasi Anggota

```mermaid
flowchart TD
    A[Splash Screen] --> B{Sudah login?}
    B -- Tidak --> C[Login / Daftar]
    B -- Ya --> D[Beranda]
    C --> D
    D --> E[Katalog]
    D --> F[Pinjaman Saya]
    D --> G[Profil]
    E --> H[Detail Buku]
    H --> I[Pilih Durasi]
    I --> J[Konfirmasi Pinjaman]
    J --> K[Status Permintaan]
    K --> L[Pembayaran]
    L --> M[Kode Akses]
    M --> N[Pengambilan Buku]
    F --> O[Detail Riwayat]
```

Bottom navigation yang direkomendasikan:
- Beranda
- Katalog
- Pinjaman
- Profil

### 6.2 Navigasi Admin

Sidebar:
- Dashboard
- Data Buku
- Kategori
- Anggota
- Peminjaman
- Pembayaran
- Pengembalian
- Laporan
- Pengaturan
- Pengguna & Role (khusus admin)

## 7. Rancangan Layar Anggota

### 7.1 Splash Screen
**Tujuan:** Menampilkan identitas aplikasi saat proses inisialisasi.

Elemen:
- Logo perpustakaan.
- Nama aplikasi.
- Indikator pemuatan singkat.

### 7.2 Login dan Registrasi
**Elemen:**
- Logo dan judul aplikasi.
- Input email.
- Input kata sandi.
- Tombol masuk.
- Tombol masuk dengan Google (jika diaktifkan).
- Tautan daftar akun dan lupa kata sandi.

**Validasi:**
- Format email benar.
- Kata sandi tidak kosong.
- Pesan kesalahan tidak membocorkan apakah email tertentu terdaftar.

### 7.3 Beranda
**Elemen:**
- Sapaan anggota.
- Search bar.
- Banner informasi perpustakaan.
- Kategori populer.
- Buku terbaru/rekomendasi.
- Ringkasan pinjaman aktif.
- Bottom navigation.

### 7.4 Katalog Buku
**Elemen:**
- Search bar.
- Filter kategori.
- Filter tersedia saja.
- Daftar/grid kartu buku.

**Book card menampilkan:**
- Sampul.
- Judul.
- Penulis.
- Kategori.
- Label tersedia/tidak tersedia.

### 7.5 Detail Buku
**Elemen:**
- Sampul buku.
- Judul, penulis, penerbit, tahun, ISBN.
- Deskripsi.
- Ketersediaan eksemplar.
- Tombol Ajukan Peminjaman.

Jika buku tidak tersedia, tombol pinjam dinonaktifkan dan tampilkan status yang jelas.

### 7.6 Form Peminjaman
**Elemen:**
- Ringkasan buku.
- Pilihan durasi dari konfigurasi admin.
- Perkiraan tanggal jatuh tempo.
- Catatan aturan peminjaman.
- Tombol Lanjutkan.

Sebelum pengajuan, tampilkan ringkasan agar anggota dapat memeriksa kembali pilihan.

### 7.7 Ringkasan dan Status Pinjaman
**Elemen:**
- ID permintaan.
- Judul buku.
- Durasi.
- Tanggal pengajuan.
- Status.
- Rincian biaya jika ada.
- Instruksi langkah berikutnya.

### 7.8 Pembayaran
**Elemen:**
- Total biaya.
- Rincian jenis biaya.
- Pilihan QRIS, transfer, atau tunai sesuai metode yang diaktifkan.
- Instruksi pembayaran.
- Unggah bukti jika diperlukan.
- Status verifikasi.

Jangan menampilkan status lunas sebelum konfirmasi pembayaran diterima dari backend atau petugas berwenang.

### 7.9 Kode Akses
**Elemen:**
- Kode akses yang mudah dibaca.
- ID peminjaman.
- Nama/judul buku.
- Masa berlaku kode.
- Petunjuk menunjukkan kode kepada petugas.

Kode sebaiknya hanya ditampilkan ketika status peminjaman dan pembayaran telah memenuhi syarat. Jangan menggunakan nomor urut mudah ditebak sebagai kode.

### 7.10 Pinjaman Saya
Tab atau filter:
- Menunggu.
- Aktif.
- Terlambat.
- Selesai.

Setiap item menampilkan judul, tanggal jatuh tempo, dan status.

### 7.11 Profil
**Elemen:**
- Nama anggota.
- Email dan nomor kontak.
- Edit profil.
- Informasi akun.
- Logout.

## 8. Rancangan Dashboard Admin

### 8.1 Dashboard
Kartu ringkasan:
- Total koleksi.
- Total anggota aktif.
- Permintaan menunggu.
- Peminjaman aktif.
- Buku terlambat.
- Pembayaran menunggu verifikasi.

Grafik sederhana:
- Tren peminjaman per bulan.
- Buku paling sering dipinjam.
- Komposisi status peminjaman.

### 8.2 Manajemen Buku
Tabel:
- Sampul.
- Judul.
- Penulis.
- Kategori.
- Total eksemplar.
- Tersedia.
- Status.
- Aksi edit/arsip.

Form tambah/edit:
- Judul, penulis, penerbit, tahun, ISBN.
- Kategori.
- Deskripsi.
- Upload sampul.
- Total eksemplar.
- Status publikasi.

### 8.3 Manajemen Peminjaman
Tabel:
- ID pinjaman.
- Nama anggota.
- Buku.
- Tanggal pengajuan.
- Durasi.
- Status.
- Aksi detail, setujui, tolak.

Sebelum menyetujui, sistem memeriksa stok dan batas pinjaman anggota kembali di backend.

### 8.4 Verifikasi Pembayaran
Tampilkan:
- ID pembayaran dan pinjaman.
- Nama anggota.
- Nominal.
- Metode.
- Bukti pembayaran bila ada.
- Waktu pengajuan.
- Tombol verifikasi atau tolak.
- Catatan petugas.

Semua keputusan menyimpan `verifiedBy` dan `verifiedAt`.

### 8.5 Pengembalian
Petugas mencari pinjaman berdasarkan ID, anggota, atau kode akses, kemudian:
- Memastikan identitas transaksi.
- Mencatat tanggal pengembalian.
- Memeriksa kondisi buku.
- Mencatat denda bila terlambat/rusak sesuai aturan.
- Menyelesaikan transaksi dan memperbarui stok.

### 8.6 Pengaturan
- Pilihan durasi.
- Maksimal pinjaman aktif.
- Denda per hari.
- Metode pembayaran aktif.
- Masa berlaku kode akses.
- Aturan peminjaman dan pengembalian.

Perubahan pengaturan hanya boleh dilakukan admin dan dicatat di audit log.

## 9. Alur Proses dan Status

### 9.1 Proses Peminjaman

```mermaid
flowchart TD
    A[Anggota pilih buku] --> B{Buku tersedia?}
    B -- Tidak --> C[Tampilkan tidak tersedia]
    B -- Ya --> D[Pilih durasi]
    D --> E[Ajukan pinjaman]
    E --> F[Petugas memeriksa]
    F --> G{Disetujui?}
    G -- Tidak --> H[Status ditolak + alasan]
    G -- Ya --> I{Ada biaya wajib?}
    I -- Tidak --> K[Siapkan kode akses]
    I -- Ya --> J[Pembayaran]
    J --> L{Pembayaran lunas?}
    L -- Tidak --> M[Menunggu verifikasi]
    M --> J
    L -- Ya --> K
    K --> N[Petugas validasi kode]
    N --> O[Buku diserahkan]
    O --> P[Status dipinjam]
    P --> Q[Pengembalian]
    Q --> R[Stok diperbarui]
    R --> S[Selesai]
```

### 9.2 Transisi Status Peminjaman

```mermaid
stateDiagram-v2
    [*] --> requested
    requested --> approved
    requested --> rejected
    approved --> ready_for_pickup
    ready_for_pickup --> borrowed
    borrowed --> overdue
    borrowed --> returned
    overdue --> returned
    approved --> cancelled
    ready_for_pickup --> cancelled
    returned --> [*]
```

### 9.3 Status Pembayaran
- `unpaid`: belum dibayar.
- `pending_verification`: menunggu pemeriksaan petugas.
- `paid`: telah diverifikasi lunas.
- `rejected`: bukti/konfirmasi ditolak.
- `refunded`: dana dikembalikan jika kebijakan mendukung.

### 9.4 Status Kode Akses
- `active`: dapat divalidasi.
- `used`: sudah digunakan.
- `expired`: melewati masa berlaku.
- `revoked`: dibatalkan oleh sistem/admin.

## 10. Rancangan Database Firestore

### 10.1 Struktur Koleksi

```text
users/{uid}
books/{bookId}
categories/{categoryId}
loans/{loanId}
payments/{paymentId}
accessCodes/{codeId}
settings/library
auditLogs/{logId}
notifications/{notificationId}
```

### 10.2 Contoh Dokumen

**users/{uid}**
```json
{
  "name": "Nama Anggota",
  "email": "anggota@example.com",
  "phone": "08xxxxxxxxxx",
  "role": "member",
  "isActive": true,
  "createdAt": "serverTimestamp"
}
```

**books/{bookId}**
```json
{
  "title": "Judul Buku",
  "author": "Nama Penulis",
  "publisher": "Nama Penerbit",
  "year": 2025,
  "isbn": "9780000000000",
  "categoryId": "kategori-01",
  "description": "Deskripsi buku",
  "coverUrl": "storage-url",
  "totalCopies": 5,
  "availableCopies": 3,
  "isActive": true,
  "createdAt": "serverTimestamp",
  "updatedAt": "serverTimestamp"
}
```

**loans/{loanId}**
```json
{
  "userId": "firebase-uid",
  "bookId": "book-id",
  "durationDays": 7,
  "requestedAt": "serverTimestamp",
  "approvedAt": null,
  "borrowedAt": null,
  "dueAt": null,
  "returnedAt": null,
  "status": "requested",
  "approvedBy": null
}
```

**payments/{paymentId}**
```json
{
  "loanId": "loan-id",
  "userId": "firebase-uid",
  "amount": 0,
  "type": "service_fee",
  "method": "qris",
  "status": "pending_verification",
  "proofUrl": null,
  "verifiedBy": null,
  "verifiedAt": null,
  "createdAt": "serverTimestamp"
}
```

**accessCodes/{codeId}**
```json
{
  "loanId": "loan-id",
  "userId": "firebase-uid",
  "codeHash": "server-generated-hash",
  "issuedAt": "serverTimestamp",
  "expiresAt": "timestamp",
  "usedAt": null,
  "status": "active"
}
```

Catatan:
- Contoh di atas hanya struktur ilustratif, bukan data produksi.
- Simpan waktu sebagai Firestore Timestamp.
- Kode akses sebaiknya disimpan dalam bentuk hash atau token aman; kode mentah hanya ditampilkan kepada pengguna yang berhak.
- Query katalog perlu dirancang bersama indeks Firestore untuk pencarian/filter yang digunakan.

## 11. Keamanan dan Privasi

1. Gunakan Firebase Authentication untuk identitas.
2. Terapkan role `member`, `staff`, dan `admin`.
3. Batasi anggota hanya membaca profil, pinjaman, pembayaran, dan notifikasi miliknya.
4. Batasi perubahan katalog dan konfigurasi hanya untuk petugas/admin sesuai izin.
5. Operasi kritis dilakukan melalui Cloud Functions dengan validasi server.
6. Jangan menyimpan password sendiri atau menaruh secret di aplikasi klien.
7. Validasi tipe dan ukuran file upload.
8. Jangan menaruh bukti pembayaran atau data privat pada URL publik tanpa kontrol akses.
9. Catat perubahan role, stok, pembayaran, persetujuan, dan pengembalian pada audit log.
10. Gunakan App Check, pembatasan request, dan pemantauan abuse jika sesuai kebutuhan.
11. Uji Firebase Security Rules sebelum rilis.
12. Siapkan prosedur backup dan pemulihan data.

## 12. Struktur Folder yang Disarankan

### 12.1 Flutter App

```text
lib/
  app/
    app.dart
    router/
    theme/
  core/
    constants/
    errors/
    utils/
    widgets/
  features/
    auth/
      data/
      domain/
      presentation/
    home/
    catalog/
    book_detail/
    loans/
    payments/
    access_code/
    profile/
  services/
    firebase/
  main.dart
```

### 12.2 Web Admin (jika menggunakan Flutter Web)

```text
lib/
  app/
  core/
  features/
    dashboard/
    books/
    categories/
    members/
    loans/
    payments/
    returns/
    reports/
    settings/
  services/
  main.dart
```

Pemisahan folder dapat disesuaikan dengan pola arsitektur dan state management yang dipilih. Hindari membuat abstraksi berlebihan untuk MVP.

## 13. Rekomendasi State Management dan Pola Implementasi

- Pilih satu state management (misalnya Riverpod atau Bloc) dan gunakan konsisten.
- Pisahkan widget/UI dari logika bisnis.
- Gunakan repository untuk akses Firestore.
- Gunakan model data dengan serialisasi yang tervalidasi.
- Gunakan service layer untuk memanggil Cloud Functions.
- Tangani loading, empty, success, dan error state di setiap fitur.
- Hindari akses Firestore langsung dari widget yang kompleks.

## 14. Strategi Pengujian

| Jenis | Fokus | Contoh skenario |
|---|---|---|
| Unit test | Logika bisnis | Hitung jatuh tempo dan denda |
| Widget test | Komponen UI | Form login, kartu buku, status pinjaman |
| Integration test | Integrasi Firebase | Login dan pengajuan pinjaman |
| Black-box | Perilaku sistem | Buku tersedia/tidak tersedia, pembayaran valid/tidak |
| Security Rules test | Hak akses | Anggota tidak dapat membaca pinjaman anggota lain |
| Backend test | Cloud Functions | Stok tidak minus, kode hanya sekali pakai |
| UAT | Kesesuaian kebutuhan | Anggota dan petugas mencoba alur lengkap |
| Regression test | Dampak perubahan | Fitur katalog tetap berjalan setelah modul pinjaman berubah |

### Skenario Uji Prioritas
1. Login dengan data benar dan salah.
2. Anggota mencari buku dan membuka detail.
3. Anggota mencoba meminjam buku yang tersedia.
4. Dua anggota mengajukan eksemplar terakhir secara bersamaan.
5. Petugas menyetujui dan menolak permintaan.
6. Pembayaran manual menunggu verifikasi dan kemudian disetujui/ditolak.
7. Kode tidak muncul sebelum syarat terpenuhi.
8. Kode valid berhasil digunakan satu kali.
9. Kode kedaluwarsa atau telah digunakan ditolak.
10. Pengembalian memperbarui stok dan status pinjaman.
11. Anggota tidak dapat mengakses data milik anggota lain.
12. Admin dapat mengubah aturan; anggota tidak dapat mengubahnya.

## 15. Deployment dan Operasional

Lingkungan:
- Development: proyek Firebase development.
- Staging: pengujian integrasi dan UAT.
- Production: proyek Firebase produksi terpisah.

Checklist rilis:
- Firebase Rules ditinjau.
- Cloud Functions diuji.
- Konfigurasi environment dan secret aman.
- Backup dan pemulihan diperiksa.
- Build Android diuji pada perangkat nyata.
- Dashboard diuji pada browser desktop.
- Crash/error monitoring aktif.
- Panduan penggunaan anggota dan petugas tersedia.

## 16. Keputusan yang Harus Dikonfirmasi

Sebelum desain final dan implementasi, pastikan:
1. Jenis layanan: buku fisik, e-book, atau keduanya.
2. Peran kode akses: untuk mengambil buku, membuka e-book, atau keduanya.
3. Aturan durasi, batas jumlah pinjaman, dan perhitungan denda.
4. Apakah pembayaran berlaku untuk semua pinjaman atau hanya denda/biaya tertentu.
5. Apakah pembayaran QRIS cukup diverifikasi manual atau harus otomatis.
6. Apakah dashboard admin menggunakan Flutter Web.
7. Metode login yang diaktifkan: email/password, Google, atau keduanya.

---

**Catatan:** Dokumen ini merupakan rancangan awal. Detail yang belum diputuskan harus dikonfirmasi dengan pengelola perpustakaan sebelum dijadikan aturan produksi.
