# PRODUCT REQUIREMENTS DOCUMENT (PRD)
## Aplikasi Perpustakaan Digital

**Versi:** 1.0  
**Status:** Draft untuk pengembangan MVP  
**Tanggal:** 6 November 2026  
**Platform target:** Android (pengguna) dan Web Admin (pengelola)  
**Teknologi utama:** Flutter, Firebase

---

## 1. Ringkasan Produk

Aplikasi Perpustakaan Digital adalah sistem untuk membantu anggota mencari koleksi, mengajukan peminjaman, menentukan durasi pinjam, menyelesaikan biaya atau denda, dan memperoleh kode akses peminjaman. Pengelola menggunakan dashboard web untuk mengatur koleksi, anggota, permintaan peminjaman, pembayaran, dan pengembalian.

Aplikasi dirancang untuk mendukung layanan buku fisik dan dapat diperluas untuk buku digital. Pada MVP, mekanisme buku fisik menjadi alur operasional utama. Fitur membaca buku digital hanya diaktifkan jika perpustakaan memiliki hak distribusi dan file digital yang sah.

## 2. Latar Belakang dan Masalah

Proses pencarian dan peminjaman buku secara manual dapat menyulitkan anggota untuk mengetahui ketersediaan koleksi dan status permintaan. Petugas juga membutuhkan pencatatan yang rapi agar data koleksi, peminjaman, pembayaran, serta pengembalian tetap konsisten.

Masalah yang ingin diselesaikan:
- Anggota kesulitan mencari koleksi berdasarkan judul, penulis, atau kategori.
- Informasi ketersediaan buku belum dapat diketahui secara cepat.
- Durasi dan tanggal jatuh tempo peminjaman perlu dicatat secara konsisten.
- Biaya layanan atau denda membutuhkan rincian dan status pembayaran yang jelas.
- Petugas membutuhkan dashboard terpusat untuk mengelola buku dan transaksi.
- Anggota membutuhkan bukti/kode akses untuk proses pengambilan atau validasi peminjaman.

## 3. Tujuan Produk

1. Menyediakan katalog buku yang mudah dicari dan diperbarui.
2. Memudahkan anggota mengajukan peminjaman melalui aplikasi.
3. Menampilkan durasi, tanggal jatuh tempo, dan status peminjaman.
4. Menyediakan pencatatan pembayaran dan verifikasi oleh petugas.
5. Menerbitkan kode akses unik setelah persyaratan peminjaman terpenuhi.
6. Membantu petugas mengelola koleksi, anggota, peminjaman, dan laporan.
7. Menyediakan fondasi sistem yang dapat dikembangkan ke iOS dan layanan buku digital.

## 4. Pengguna dan Hak Akses

### 4.1 Anggota
- Membuat akun dan masuk.
- Melihat, mencari, dan memfilter katalog.
- Melihat detail serta ketersediaan buku.
- Mengajukan peminjaman dan memilih durasi yang diizinkan.
- Melihat ringkasan biaya dan instruksi pembayaran.
- Melihat kode akses setelah permintaan disetujui dan kewajiban pembayaran lunas.
- Melihat riwayat dan status peminjaman.

### 4.2 Petugas Perpustakaan
- Masuk ke dashboard web.
- Memeriksa dan memproses permintaan peminjaman.
- Memverifikasi pembayaran manual.
- Memvalidasi kode akses saat pengambilan buku.
- Mencatat pengembalian dan kondisi buku.
- Melihat data anggota serta laporan operasional sesuai izin.

### 4.3 Admin
- Memiliki seluruh hak petugas.
- Mengelola akun petugas dan peran.
- Mengelola data buku, kategori, aturan durasi, biaya, dan denda.
- Mengatur metode pembayaran yang tersedia.
- Melihat laporan dan audit aktivitas.

Hak akses menerapkan prinsip least privilege. Anggota tidak boleh mengakses data anggota lain atau fungsi administrasi.

## 5. Platform dan Teknologi

| Lapisan | Teknologi yang direncanakan | Keterangan |
|---|---|---|
| Aplikasi anggota | Flutter | Android pada MVP; dapat dikembangkan ke iOS |
| Dashboard admin | Flutter Web atau web admin terpisah | Dipakai petugas dan admin |
| Autentikasi | Firebase Authentication | Email/password dan/atau Google Sign-In |
| Database | Cloud Firestore | Data katalog, anggota, pinjaman, pembayaran |
| Penyimpanan | Firebase Storage | Sampul buku dan berkas pendukung |
| Backend logic | Cloud Functions for Firebase | Pembuatan kode, validasi status, perhitungan biaya |
| Notifikasi | Firebase Cloud Messaging | Pengingat dan pembaruan status |
| Analitik dan pemantauan | Firebase Analytics/Crashlytics (opsional) | Evaluasi penggunaan dan error |

Catatan: integrasi pembayaran otomatis belum diasumsikan. QRIS, tunai, dan transfer dapat dimulai dengan instruksi pembayaran serta verifikasi petugas. Integrasi payment gateway ditambahkan setelah penyedia dan biaya layanan dipilih.

## 6. Ruang Lingkup

### 6.1 Fitur MVP (In Scope)
1. Registrasi, login, logout, dan profil anggota.
2. Katalog, pencarian, filter kategori, dan detail buku.
3. Informasi jumlah eksemplar dan status ketersediaan.
4. Pengajuan peminjaman dan pilihan durasi yang diatur admin.
5. Ringkasan transaksi dan biaya yang berlaku.
6. Metode pembayaran QRIS, tunai, dan transfer dengan status verifikasi.
7. Kode akses peminjaman unik setelah syarat terpenuhi.
8. Riwayat dan status peminjaman anggota.
9. Dashboard admin untuk buku, kategori, anggota, peminjaman, pembayaran, dan pengembalian.
10. Laporan dasar jumlah buku, peminjaman aktif, keterlambatan, dan pembayaran.

### 6.2 Di Luar MVP / Pengembangan Berikutnya
- Pembaca e-book dalam aplikasi dan DRM.
- Integrasi payment gateway otomatis.
- Reservasi antrean untuk buku yang sedang dipinjam.
- Rekomendasi buku berbasis AI.
- Rating dan ulasan.
- Integrasi RFID/barcode scanner khusus.
- Multi-cabang dan transfer koleksi antar-cabang.
- Laporan analitik lanjutan.

## 7. Alur Pengguna Utama

### 7.1 Alur Anggota
1. Anggota membuka aplikasi.
2. Anggota mendaftar atau masuk.
3. Aplikasi menampilkan beranda dan katalog.
4. Anggota mencari buku dan membuka detail.
5. Anggota memilih durasi yang tersedia.
6. Sistem memeriksa ketersediaan dan kelayakan anggota.
7. Aplikasi menampilkan ringkasan permintaan, tanggal jatuh tempo, serta biaya jika ada.
8. Anggota mengirim permintaan peminjaman.
9. Petugas memproses permintaan sesuai kebijakan.
10. Jika ada biaya, anggota memilih metode pembayaran.
11. Pembayaran diverifikasi atau dikonfirmasi sesuai metode.
12. Sistem menerbitkan kode akses ketika seluruh persyaratan terpenuhi.
13. Anggota menunjukkan kode kepada petugas untuk pengambilan buku.
14. Petugas memvalidasi kode dan menyerahkan buku.
15. Saat buku dikembalikan, petugas memperbarui status peminjaman.

### 7.2 Alur Admin/Petugas
1. Petugas masuk ke dashboard.
2. Petugas melihat ringkasan permintaan baru.
3. Petugas memeriksa kelayakan anggota dan stok.
4. Petugas menyetujui atau menolak permintaan dengan alasan.
5. Petugas memverifikasi pembayaran bila diperlukan.
6. Sistem menampilkan kode akses yang dapat divalidasi.
7. Petugas mencatat pengambilan dan pengembalian.
8. Admin memantau laporan serta mengelola aturan.

## 8. Persyaratan Fungsional

| ID | Fitur | Kebutuhan dan kriteria penerimaan | Prioritas |
|---|---|---|---|
| FR-01 | Autentikasi | Anggota dapat daftar, login, logout, dan reset kata sandi. Akses gagal menampilkan pesan yang jelas. | Must |
| FR-02 | Profil anggota | Anggota dapat melihat dan memperbarui data profil dasar. Data sensitif tidak ditampilkan ke pengguna lain. | Must |
| FR-03 | Katalog buku | Aplikasi menampilkan judul, penulis, kategori, sampul, deskripsi, dan ketersediaan. | Must |
| FR-04 | Pencarian dan filter | Anggota dapat mencari berdasarkan judul/penulis dan memfilter kategori atau ketersediaan. | Must |
| FR-05 | Detail buku | Halaman detail menampilkan informasi buku dan jumlah/status eksemplar yang dapat dipinjam. | Must |
| FR-06 | Pengajuan pinjaman | Anggota memilih durasi yang diizinkan. Sistem memeriksa stok dan batas pinjaman sebelum permintaan disimpan. | Must |
| FR-07 | Aturan pinjaman | Sistem mencatat tanggal pengajuan, persetujuan, mulai pinjam, dan jatuh tempo sesuai proses operasional. | Must |
| FR-08 | Biaya dan denda | Sistem menampilkan rincian biaya/denda dan statusnya. Besaran biaya ditentukan admin. | Must |
| FR-09 | Pembayaran | Anggota dapat memilih metode yang diaktifkan. Pembayaran manual memiliki status menunggu verifikasi hingga petugas mengonfirmasi. | Must |
| FR-10 | Kode akses | Kode unik dibuat oleh backend setelah persetujuan dan pembayaran wajib lunas. Kode hanya dapat digunakan sesuai aturan. | Must |
| FR-11 | Riwayat pinjaman | Anggota dapat melihat pinjaman aktif, selesai, ditolak, dan terlambat. | Must |
| FR-12 | Manajemen buku | Admin dapat menambah, mengubah, mengarsipkan buku, kategori, dan jumlah eksemplar. | Must |
| FR-13 | Manajemen transaksi | Petugas dapat menyetujui/menolak permintaan, memverifikasi pembayaran, dan mencatat pengembalian. | Must |
| FR-14 | Validasi kode | Petugas dapat memvalidasi kode dan sistem menolak kode tidak valid, kedaluwarsa, atau sudah digunakan. | Must |
| FR-15 | Dashboard dan laporan | Admin melihat ringkasan buku, anggota, pinjaman aktif, keterlambatan, dan pembayaran. | Should |
| FR-16 | Notifikasi | Sistem mengirim pemberitahuan status pinjaman dan pengingat jatuh tempo. | Should |

## 9. Aturan Bisnis

1. Buku hanya dapat dipinjam jika tersedia dan anggota memenuhi kebijakan perpustakaan.
2. Jumlah pinjaman aktif per anggota dan pilihan durasi ditetapkan admin.
3. Stok harus dikurangi atau dikunci secara atomik ketika permintaan disetujui agar tidak terjadi peminjaman ganda.
4. Tanggal jatuh tempo dihitung berdasarkan tanggal mulai pinjam dan aturan durasi.
5. Denda keterlambatan dihitung berdasarkan kebijakan yang dikonfigurasi admin; nominal tidak boleh ditanam permanen di aplikasi.
6. Pembayaran manual berstatus `pending_verification` sampai diverifikasi petugas.
7. Kode akses tidak boleh diterbitkan sebelum permintaan disetujui dan kewajiban pembayaran yang berlaku lunas.
8. Kode akses harus acak, unik, memiliki masa berlaku, terkait satu transaksi, dan ditandai telah digunakan setelah validasi berhasil.
9. Pengembalian buku harus memperbarui status pinjaman dan stok.
10. Perubahan penting (stok, status pembayaran, persetujuan, pengembalian, role) dicatat dalam audit log.

## 10. Status Data

### Status peminjaman
`requested` → `approved` → `ready_for_pickup` → `borrowed` → `returned`

Status alternatif: `rejected`, `cancelled`, `overdue`.

### Status pembayaran
`unpaid`, `pending_verification`, `paid`, `rejected`, `refunded` (jika kebijakan pengembalian dana tersedia).

### Status kode akses
`active`, `used`, `expired`, `revoked`.

## 11. Persyaratan Nonfungsional

- **Keamanan:** Terapkan Firebase Security Rules berdasarkan UID dan role; operasi sensitif dilakukan di backend.
- **Privasi:** Kumpulkan data anggota seperlunya dan batasi akses data pribadi.
- **Kinerja:** Katalog dan pencarian harus responsif pada jaringan seluler yang wajar.
- **Konsistensi:** Perubahan stok, pinjaman, pembayaran, dan kode akses harus transaksional/tervalidasi.
- **Ketersediaan:** Tangani kegagalan jaringan dan tampilkan status proses yang mudah dipahami.
- **Kemudahan penggunaan:** Navigasi sederhana, bahasa Indonesia, tombol dan pesan yang jelas.
- **Kompatibilitas:** Layout responsif pada ukuran layar Android umum; dashboard mendukung desktop/tablet.
- **Pemeliharaan:** Pisahkan UI, state management, repository, dan layanan backend.
- **Aksesibilitas:** Kontras teks memadai, ukuran sentuh nyaman, dan label elemen jelas.

## 12. Model Data Awal

| Koleksi | Field utama |
|---|---|
| `users` | `uid`, `name`, `email`, `phone`, `role`, `createdAt`, `isActive` |
| `books` | `bookId`, `title`, `author`, `publisher`, `year`, `isbn`, `categoryId`, `description`, `coverUrl`, `totalCopies`, `availableCopies`, `isActive` |
| `categories` | `categoryId`, `name`, `description` |
| `loans` | `loanId`, `userId`, `bookId`, `requestedAt`, `approvedAt`, `borrowedAt`, `dueAt`, `returnedAt`, `durationDays`, `status` |
| `payments` | `paymentId`, `loanId`, `userId`, `amount`, `type`, `method`, `status`, `proofUrl`, `verifiedBy`, `verifiedAt` |
| `accessCodes` | `codeId`, `loanId`, `codeHash`, `issuedAt`, `expiresAt`, `usedAt`, `status` |
| `settings` | `maxActiveLoans`, `allowedDurations`, `finePerDay`, `paymentMethods`, `codeValidityMinutes` |
| `auditLogs` | `logId`, `actorId`, `action`, `targetType`, `targetId`, `createdAt`, `metadata` |

Model ini merupakan rancangan awal. Field final perlu disesuaikan dengan aturan perpustakaan dan kebutuhan implementasi Firestore.

## 13. Metrik Keberhasilan

- Jumlah anggota yang berhasil mendaftar.
- Jumlah pencarian dan detail buku yang dibuka.
- Jumlah permintaan peminjaman yang berhasil diproses.
- Persentase transaksi pembayaran yang berhasil diverifikasi.
- Rata-rata waktu pemrosesan permintaan.
- Jumlah kesalahan stok atau transaksi ganda.
- Jumlah pinjaman terlambat dan tingkat pengembalian tepat waktu.
- Kepuasan anggota dan petugas berdasarkan UAT.

Target angka ditentukan setelah uji coba awal.

## 14. Risiko dan Mitigasi

| Risiko | Mitigasi |
|---|---|
| Stok tidak konsisten | Gunakan transaksi backend dan validasi stok sebelum persetujuan |
| Pembayaran palsu/duplikat | Verifikasi petugas, simpan bukti, dan catat petugas serta waktu verifikasi |
| Kode disalahgunakan | Kode acak, masa berlaku, validasi server, dan sekali pakai |
| Aturan pinjaman berubah | Simpan aturan dalam konfigurasi yang hanya dapat diubah admin |
| Data pribadi bocor | Security Rules, role-based access, dan audit akses |
| Hak cipta buku digital | Aktifkan e-book hanya jika perpustakaan memiliki hak distribusi |

## 15. Rencana Pengembangan

### Tahap 1 — Fondasi
- Setup Flutter, Firebase, autentikasi, role, dan struktur database.
- Implementasi navigasi dan desain dasar.

### Tahap 2 — Katalog
- CRUD buku/kategori pada admin.
- Katalog, pencarian, filter, dan detail pada aplikasi anggota.

### Tahap 3 — Peminjaman
- Pengajuan, persetujuan, durasi, stok, jatuh tempo, dan riwayat.

### Tahap 4 — Pembayaran dan kode akses
- Pencatatan metode pembayaran.
- Verifikasi manual.
- Pembuatan dan validasi kode akses.

### Tahap 5 — Pengembalian dan laporan
- Pencatatan pengembalian, denda, dashboard, dan laporan dasar.

### Tahap 6 — Pengujian dan rilis
- Unit test, integration test, black-box test, security rules test, dan UAT.
- Perbaikan temuan sebelum rilis MVP.

## 16. Kriteria MVP Siap Dirilis

MVP dinyatakan siap diuji/rilis apabila:
- Anggota dapat daftar dan login.
- Katalog menampilkan data buku yang benar.
- Peminjaman hanya berhasil jika stok tersedia dan anggota memenuhi aturan.
- Petugas dapat menyetujui atau menolak permintaan.
- Pembayaran memiliki status dan proses verifikasi yang jelas.
- Kode akses hanya diterbitkan setelah syarat terpenuhi dan tidak dapat dipakai dua kali.
- Pengembalian memperbarui status pinjaman serta ketersediaan buku.
- Hak akses anggota, petugas, dan admin telah diuji.
- Skenario utama lulus pengujian dan tidak ada bug kritis terbuka.

## 17. Asumsi dan Pertanyaan yang Perlu Diputuskan

Asumsi dokumen:
- MVP menggunakan Android untuk anggota dan dashboard web untuk admin.
- Flutter dan Firebase digunakan sesuai konsep proyek.
- Pembayaran manual diverifikasi petugas; payment gateway otomatis belum termasuk.
- Buku fisik menjadi alur utama MVP.

Keputusan yang perlu dikonfirmasi sebelum implementasi:
1. Apakah perpustakaan menyediakan buku fisik, buku digital, atau keduanya?
2. Apakah anggota harus membayar biaya peminjaman, atau pembayaran hanya untuk denda/biaya tertentu?
3. Berapa lama pilihan durasi dan batas maksimal buku yang boleh dipinjam?
4. Apakah kode akses dipakai untuk pengambilan buku fisik, akses e-book, atau keduanya?
5. Apakah login cukup menggunakan Google, atau juga email dan kata sandi?
6. Siapa yang berwenang menyetujui peminjaman dan memverifikasi pembayaran?

---

**Dokumen ini adalah baseline kebutuhan produk. Perubahan kebijakan perpustakaan perlu dicatat sebagai revisi PRD sebelum implementasi fitur terkait.**
