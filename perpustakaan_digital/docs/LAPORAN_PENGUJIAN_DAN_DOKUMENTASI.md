# Laporan Pengujian, Dokumentasi API, & Panduan Build APK
## Perpustakaan Digital (`com.perpustakaandigital.mobile`)

---

## 1. Checklist & Hasil Pengujian Menyeluruh

| Kategori | Nama Fitur | Skenario Pengujian | Hasil yang Diharapkan | Hasil Aktual | Status | Catatan Perbaikan |
|---|---|---|---|---|---|---|
| **Static Analysis** | Backend & Flutter Source | Menjalankan `dart analyze` (backend) dan `flutter analyze` (mobile/web) | 0 error, 0 warning | 0 issues found pada backend dan Flutter | **BERHASIL** | Memperbaiki `AppTypography` & `AppColors` pada layar baru serta menghapus method tidak terpakai |
| **API & Database** | Health, Books, Auth, Loans, Payments, AccessCode, Return, Notifications | Menjalankan `perpustakaan_backend/bin/server.dart` pada port 8085 dan memanggil seluruh alur endpoint secara berurutan | Seluruh endpoint merespons HTTP 200/201 dan menulis ke `perpustakaan_db.json` | `HEALTH: online`, `BOOKS_COUNT: 7`, `REGISTER: True`, `LOAN_CREATED`, `PROOF: True`, `VERIFY: True`, `VALIDATE_CODE: True`, `RETURN: True`, `NOTIFS: 4` | **BERHASIL** | Menambahkan endpoint `/api/auth/register`, `/api/users/:id`, `/api/payments/:id/proof`, `/api/access-codes`, dan `/api/notifications` |
| **Functional & Business Rules** | Peminjaman, Pembayaran, Kode Akses, & Pengembalian | Menguji pemotongan stok atomik, larangan terbit kode sebelum lunas, verifikasi admin, serah terima, dan pengembalian buku | Stok berkurang saat pinjam, kode terbit hanya setelah `paid`, stok kembali saat `returned` | Seluruh 10 test pada `test/unit_test.dart` & 4 test bisnis di `test/widget_test.dart` lulus | **BERHASIL** | Menambahkan validasi `StateError` jika buku habis atau melebihi 5 pinjaman aktif |
| **Authentication & Security** | Hak Akses E-Book & Role | Menguji `canReadEbook` sebelum dan sesudah pinjaman disetujui, serta akses admin vs member | Member tidak dapat membaca E-Book sebelum pinjaman disetujui/lunas | `canReadEbook` bernilai `false` sebelum pinjam dan `true` setelah verifikasi admin | **BERHASIL** | Password tidak disimpan di `UserModel` atau state lokal |
| **UI/UX & Responsive** | Layar Smartphone Kecil (`360x640`) & Standar (`412x915`) | Merender `MemberMainLayout`, `HomeScreen`, `BookCardGrid`, `NotificationsScreen`, `SettingsScreen`, `EbookReaderScreen` | Tidak ada RenderFlex overflow maupun assertion error | 0 overflow & 0 assertion pada seluruh viewport uji (`18/18` test lulus) | **BERHASIL** | Memperbaiki `Row` overflow di `home_screen.dart`, `status_badge.dart`, `book_card.dart`, `loan_history_tab.dart`, serta membungkus `ListTile` dengan `Material` |
| **Web Compatibility** | Production Web Build | Menjalankan `flutter build web` setelah seluruh perubahan | Build Web selesai tanpa error | `Built build\web` sukses | **BERHASIL** | Aplikasi website tetap berjalan baik |
| **Android Build** | Build APK (`flutter build apk --debug`) | Menjalankan `flutter doctor` & `flutter build apk --debug` | File `app-debug.apk` terbentuk | Gagal karena **Android SDK & Java JDK belum terpasang** (`Unable to locate Android SDK`) | **TERKENDALA LINGKUNGAN** | Seluruh konfigurasi Android (`com.perpustakaandigital.mobile`, `MainActivity.kt`, `AndroidManifest.xml`, `launch_background.xml`, `PopScope`) sudah siap |

---

## 2. Panduan Build APK & Instalasi

### Prasyarat (Di Komputer Pengembang)
1. Pasang **Android Studio** (termasuk **Android SDK** & **JDK 17**).
2. Verifikasi kesiapan dengan `flutter doctor`.

### Langkah Menjalankan Backend + Aplikasi
1. Jalankan server backend:
   ```powershell
   dart "perpustakaan_backend/bin/server.dart"
   ```
2. Jalankan build APK Debug:
   ```powershell
   cd perpustakaan_digital
   flutter build apk --debug
   ```
   Lokasi output: `perpustakaan_digital/build/app/outputs/flutter-apk/app-debug.apk`
3. Jalankan build APK Release:
   ```powershell
   cd perpustakaan_digital
   flutter build apk --release
   ```
   Lokasi output: `perpustakaan_digital/build/app/outputs/flutter-apk/app-release.apk`

### Instalasi di Smartphone Android
1. Salin `app-debug.apk` ke smartphone Android.
2. Buka file APK dari File Manager, aktifkan izin **Install Unknown Apps** bila diminta, lalu ketuk **Install**.
3. Untuk sinkronisasi dengan backend di PC (satu jaringan Wi-Fi), buka **Profil → Pengaturan Aplikasi** pada aplikasi, masukkan `http://<IP-PC>:8080`, lalu ketuk **Simpan & Sinkronkan Data**.
