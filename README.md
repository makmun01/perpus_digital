# Aplikasi Perpustakaan Digital — Proyek Mobile Technology

Aplikasi mobile & web lintas platform (**Flutter**) lengkap dengan **Backend REST API (Dart)** untuk sistem manajemen peminjaman buku perpustakaan digital, pembayaran, verifikasi admin, dan tiket kode akses berbasis QR Code.

---

## Arsitektur Proyek

```text
APK Perpustakaan Digital/
├── perpustakaan_digital/      # Aplikasi Mobile & Web (Flutter Material 3)
│   ├── android/               # Konfigurasi build Android APK
│   ├── web/                   # Konfigurasi Flutter Web
│   ├── lib/
│   │   ├── core/
│   │   │   ├── models/        # Model data (User, Book, Loan, Payment, AccessCode)
│   │   │   ├── services/      # AppStateProvider (ChangeNotifier) & ApiService (HTTP)
│   │   │   ├── theme/         # Design system (Navy Blue, White, Light Blue)
│   │   │   └── widgets/       # Reusable UI components
│   │   └── features/
│   │       ├── member/        # 15 Layar Aplikasi Anggota
│   │       └── admin/         # 9 Layar Portal Admin & Petugas
│   └── test/                  # Unit & Widget Tests
└── perpustakaan_backend/      # Server REST API & Database JSON Persisten
    ├── bin/server.dart        # HTTP REST Server (Port 8080)
    ├── database/              # Database JSON & manager
    └── firebase/              # Skema Firestore Rules & Cloud Functions
```

---

## Fitur Utama

### A. Aplikasi Anggota (15 Layar)
1. **Splash & Onboarding** (3 slide interaktif)
2. **Autentikasi** (Login Email, Google, Apple ID, & Registrasi Anggota)
3. **Beranda Dinamis** (Avatar & nama otomatis sesuai user login, ringkasan pinjaman aktif)
4. **Katalog & Pencarian Buku** (Filter kategori & ketersediaan stok)
5. **Detail Buku & Alur Peminjaman** (Pilih durasi 3–30 hari, ringkasan biaya)
6. **Pembayaran** (QRIS dengan QR Code asli, Transfer Bank, Tunai + konfirmasi bukti)
7. **Status Pembayaran & Tiket Kode Akses** (QR Code unik terbit hanya setelah status LUNAS)
8. **Profil Anggota** (Kartu anggota digital, edit profil, notifikasi, tata tertib, bantuan)

### B. Portal Admin & Petugas (9 Layar)
1. **Admin Login & Dashboard Statistik**
2. **Manajemen Buku** (Tambah, Edit, Hapus, & Ubah Ketersediaan Stok)
3. **Manajemen Peminjaman & Validasi Kode Akses**
4. **Manajemen & Verifikasi Pembayaran** (Otomatis menerbitkan Kode Akses saat disetujui)

---

## Cara Menjalankan

### 1. Jalankan Backend REST API
```bash
dart perpustakaan_backend/bin/server.dart
```
Server berjalan di `http://localhost:8080` (Health check: `/api/health`).

### 2. Jalankan Aplikasi Flutter
- **Web Browser**:
  ```bash
  cd perpustakaan_digital
  flutter run -d web-server --web-port=3000
  ```
- **Android Emulator / HP Android**:
  ```bash
  cd perpustakaan_digital
  flutter run
  ```
- **Build File APK Android**:
  ```bash
  cd perpustakaan_digital
  flutter build apk --release
  ```

### 3. Pengujian
```bash
cd perpustakaan_digital
flutter analyze
flutter test
```
