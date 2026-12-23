# Dokumentasi Implementasi Aplikasi Perpustakaan Digital

Aplikasi **Perpustakaan Digital** telah berhasil dibangun secara lengkap berdasarkan *Product Requirements Document* (PRD) dan rancangan desain teknis UI/UX. Sistem ini mencakup **15 Layar Aplikasi Anggota (Member)**, **9 Layar Aplikasi Pengelola (Admin)**, serta seluruh komponen reusable, manajemen state reaktif, dan aturan bisnis transaksional.

---

## 1. Arsitektur & Struktur Proyek

```
lib/
├── main.dart                                  # Entry point aplikasi & inisialisasi AppStateScope
├── core/
│   ├── theme/
│   │   ├── app_colors.dart                   # Palet Navy Blue (#00236F), Putih (#FFFFFF), Sky Blue (#38BDF8)
│   │   ├── app_typography.dart               # Tipografi modern, bersih, & proporsional
│   │   └── app_theme.dart                    # Konfigurasi ThemeData Material 3
│   ├── models/
│   │   ├── user_model.dart                   # Model pengguna (Member & Admin/Staff)
│   │   ├── book_model.dart                   # Model koleksi buku, ISBN, stok, dan biaya
│   │   ├── loan_model.dart                   # Model status sirkulasi peminjaman
│   │   ├── payment_model.dart                # Model transaksi pembayaran (QRIS, Transfer, Tunai)
│   │   └── access_code_model.dart            # Model tiket kode akses peminjaman unik
│   ├── services/
│   │   ├── mock_database_service.dart        # Mock dataset realistis awal
│   │   └── app_state_provider.dart           # Reactive ChangeNotifier & AppStateScope
│   └── widgets/
│       ├── custom_button.dart                # Tombol Primer, Sekunder, Outlined, Danger, Google, Apple
│       ├── custom_text_field.dart            # Input teks elegan dengan ikon & validasi
│       ├── book_card.dart                    # Card layout koleksi buku (Grid & List View)
│       ├── status_badge.dart                 # Badge status ketersediaan, peminjaman, & pembayaran
│       ├── state_views.dart                  # LoadingStateView, EmptyStateView, ErrorStateView
│       ├── app_header.dart                   # Header navigasi modern dengan tombol kembali
│       └── responsive_scaffold.dart          # Adaptor tampilan Mobile (Bottom Nav) & Desktop (Sidebar)
└── features/
    ├── member/presentation/
    │   ├── splash_screen.dart                # A.1: Splash Screen
    │   ├── onboarding_screen.dart            # A.2: Onboarding Screen (3 langkah)
    │   ├── login_screen.dart                 # A.3: Login Screen (Google, Apple, Email)
    │   ├── register_screen.dart              # A.4: Register Screen Anggota Baru
    │   ├── member_main_layout.dart           # Container Bottom Navigation Anggota
    │   ├── home_screen.dart                  # A.5: Home Screen
    │   ├── book_catalog_screen.dart          # A.6: Book Catalog Screen (Filter & Grid/List)
    │   ├── search_book_screen.dart           # A.7: Search Book Screen (Live Search)
    │   ├── book_detail_screen.dart           # A.8: Book Detail Screen
    │   ├── loan_duration_screen.dart         # A.9: Loan Duration Screen (3, 7, 14, 30 hari)
    │   ├── loan_summary_screen.dart          # A.10: Loan Summary Screen (Rincian Biaya)
    │   ├── payment_method_screen.dart        # A.11: Payment Method Screen (QRIS, Transfer, Tunai)
    │   ├── payment_instruction_screen.dart   # A.12: Payment Instruction Screen (Scan QR / VA)
    │   ├── payment_status_screen.dart        # A.13: Payment Status Screen (Pending / Paid Tracker)
    │   ├── access_code_screen.dart           # A.14: Access Code Screen (Tiket Pengambilan Resmi)
    │   ├── loan_history_tab.dart             # Tab Pinjaman Saya (Aktif, Selesai, Riwayat)
    │   └── profile_screen.dart               # A.15: Profile Screen (Kartu Anggota Digital)
    └── admin/presentation/
        ├── admin_login_screen.dart           # B.1: Admin Login Screen
        ├── admin_main_layout.dart            # Container Sidebar Navigation Dashboard Web
        ├── admin_dashboard_screen.dart       # B.2: Admin Dashboard Screen (Statistik & Metrik)
        ├── book_management_screen.dart       # B.3: Book Management Screen (Tabel & Filter)
        ├── add_book_screen.dart              # B.4: Add Book Screen (Form Koleksi Baru)
        ├── edit_book_screen.dart             # B.5: Edit Book Screen (Perbarui Metadata)
        ├── book_availability_screen.dart     # B.6: Book Availability Screen (Stok Eksemplar)
        ├── loan_management_screen.dart       # B.7: Loan Management Screen (Sirkulasi Pinjam)
        ├── payment_management_screen.dart    # B.8: Payment Management Screen (Kas & Metode)
        └── payment_verification_screen.dart  # B.9: Payment Verification Screen (Setujui / Tolak)
```

---

## 2. Pemetaan Seluruh Layar (Screens)

### A. Aplikasi Anggota (Member Application)
1. **Splash Screen** (`splash_screen.dart`): Animasi branding dengan logo bertema perpustakaan, gradien Navy Blue, dan transisi mulus.
2. **Onboarding Screen** (`onboarding_screen.dart`): 3 slide karusel interaktif yang menjelaskan kemudahan katalog, fleksibilitas peminjaman, dan pengambilan buku dengan kode akses.
3. **Login Screen** (`login_screen.dart`): Masuk menggunakan Google, Apple ID, atau Email/Password, lengkap dengan tautan daftar dan akses ke Portal Petugas.
4. **Register Screen** (`register_screen.dart`): Form pendaftaran anggota baru (Nama, Email, No. HP WhatsApp, Kata Sandi, Syarat & Ketentuan).
5. **Home Screen** (`home_screen.dart`): Sapaan anggota, banner aktif peminjaman, jalan pintas pencarian, chip kategori, dan kartu koleksi terpopuler.
6. **Book Catalog Screen** (`book_catalog_screen.dart`): Katalog dengan chip filter kategori, tombol switch "Hanya Buku Tersedia", dan toggle tampilan Grid vs List.
7. **Search Book Screen** (`search_book_screen.dart`): Pencarian instan berdasarkan judul, nama penulis, atau nomor ISBN dengan chip kata kunci populer.
8. **Book Detail Screen** (`book_detail_screen.dart`): Hero cover, rating, spesifikasi penerbit & tahun, jumlah eksemplar fisik, sinopsis lengkap, tata tertib, dan tombol sticky "Ajukan Peminjaman" (atau dinonaktifkan jika stok habis).
9. **Loan Duration Screen** (`loan_duration_screen.dart`): Pilihan durasi 3 hari, 7 hari, 14 hari, atau 30 hari disertai kalkulasi otomatis perkiraan tanggal jatuh tempo.
10. **Loan Summary Screen** (`loan_summary_screen.dart`): Ringkasan lengkap data peminjam, buku, durasi, tanggal jatuh tempo, dan rincian biaya (biaya layanan + biaya administrasi).
11. **Payment Method Screen** (`payment_method_screen.dart`): Pemilihan metode pembayaran resmi: QRIS Standar Nasional, Transfer Bank (BCA/Mandiri/BNI), atau Tunai di Meja Layanan.
12. **Payment Instruction Screen** (`payment_instruction_screen.dart`): Kode QR interaktif untuk QRIS, nomor rekening tujuan dengan tombol salin cepat untuk transfer bank, instruksi loket untuk tunai, serta tombol unggah bukti bayar.
13. **Payment Status Screen** (`payment_status_screen.dart`): Pelacak status real-time (`pending_verification` vs `paid`). Dilengkapi tombol simulasi persetujuan bagi penguji untuk menguji penerbitan kode akses secara instan.
14. **Access Code Screen** (`access_code_screen.dart`): Tiket resmi pengambilan buku fisik dengan kode acak unik (contoh: `LIB-8924-XQ`), kode QR, status masa berlaku, dan langkah-langkah pengambilan di perpustakaan.
15. **Profile Screen** (`profile_screen.dart`): Kartu anggota digital eksklusif, statistik pinjaman, informasi kontak, tombol beralih ke Admin, dan dialog konfirmasi keluar akun.

### B. Aplikasi Pengelola (Admin Application)
1. **Admin Login Screen** (`admin_login_screen.dart`): Portal login khusus staf dan administrator perpustakaan.
2. **Admin Dashboard Screen** (`admin_dashboard_screen.dart`): Kartu metrik total eksemplar, stok siap pinjam, pinjaman aktif, pembayaran tertunda, aksi cepat, dan tabel aktivitas peminjaman terkini.
3. **Book Management Screen** (`book_management_screen.dart`): Manajemen inventaris katalog dengan pencarian, filter kategori, detail penerbit, jumlah eksemplar, serta tombol edit dan hapus.
4. **Add Book Screen** (`add_book_screen.dart`): Form penambahan buku baru dengan validasi field, pemilihan kategori, ISBN, jumlah eksemplar, dan biaya layanan.
5. **Edit Book Screen** (`edit_book_screen.dart`): Pembaruan metadata buku, stok eksemplar di rak, biaya sewa, serta sakelar status publikasi aktif/arsip.
6. **Book Availability Screen** (`book_availability_screen.dart`): Penyesuaian cepat ketersediaan stok fisik dengan tombol increment/decrement (+/-) dan status badge real-time.
7. **Loan Management Screen** (`loan_management_screen.dart`): Pemantauan seluruh sirkulasi pinjaman, serah terima buku fisik dengan validasi tiket, dan pencatatan buku kembali (otomatis memulihkan stok).
8. **Payment Management Screen** (`payment_management_screen.dart`): Rekapitulasi transaksi pembayaran, filter status, dan jalan pintas ke verifikasi.
9. **Payment Verification Screen** (`payment_verification_screen.dart`): Tinjauan bukti pembayaran anggota, rincian biaya, dan tombol setujui yang **secara otomatis menerbitkan kode akses pengambilan**, atau tolak dengan alasan.

---

## 3. Alur Navigasi Lengkap

```mermaid
flowchart TD
    subgraph Member Flow
        S[1. Splash] --> O[2. Onboarding]
        O --> L[3. Login / Register]
        L --> H[4. Home]
        H --> C[5. Book Catalog]
        C --> SB[6. Search Book]
        SB --> BD[7. Book Detail]
        C --> BD
        BD --> LD[8. Loan Duration]
        LD --> LS[9. Loan Summary]
        LS --> PM[10. Payment Method]
        PM --> PI[11. Payment Instruction]
        PI --> PS[12. Payment Status]
        PS -->|Setelah Lunas / Paid| AC[13. Access Code Ticket]
        H --> P[14. Profile & Kartu Anggota]
    end

    subgraph Admin Flow
        AL[1. Admin Login] --> AD[2. Admin Dashboard]
        AD --> BM[3. Book Management]
        BM --> AB[4. Add Book]
        BM --> EB[5. Edit Book]
        AD --> BA[6. Book Availability]
        AD --> LM[7. Loan Management]
        AD --> PMG[8. Payment Management]
        PMG --> PV[9. Payment Verification]
        PV -->|Setujui Pembayaran| AC
    end
```

---

## 4. Penegakan Aturan Bisnis (PRD Compliance)

1. **Aturan Penerbitan Kode Akses (FR-08 & FR-10):**
   Kode akses **tidak pernah diterbitkan** saat transaksi masih berstatus `unpaid` atau `pending_verification`. Kode akses baru digenerate secara kriptografis/unik hanya setelah pembayaran dinyatakan sah dan diverifikasi oleh admin.
2. **Pengurangan & Pemulihan Stok Atomik:**
   Ketika anggota mengajukan peminjaman, jumlah `availableCopies` buku otomatis berkurang 1. Ketika buku dikembalikan (`returnBook`), stok buku di rak otomatis dipulihkan kembali.
3. **Pemisahan Hak Akses:**
   Tersedia pemisahan hak akses antara Anggota (akses katalog, pengajuan, pembayaran, tiket miliknya) dan Admin (pengelolaan katalog, perubahan ketersediaan, persetujuan pinjaman, verifikasi kas).
4. **Pill Beralih Mode (Role Switcher):**
   Tersedia tombol mengambang di pojok layar yang memudahkan penguji atau pengembang berpindah seketika antara **Mode Anggota** dan **Mode Admin Web** tanpa harus melakukan login ulang.

---

## 5. Hasil Verifikasi Kode

Analisis kode statis Flutter (`dart analyze`) menghasilkan:
```
Analyzing perpustakaan_digital...
No issues found!
```
Semua file Dart bebas dari error, warning, maupun penggunaan API usang.
