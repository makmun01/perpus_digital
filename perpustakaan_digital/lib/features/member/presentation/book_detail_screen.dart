import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/models/book_model.dart';
import '../../../core/services/app_state_provider.dart';
import 'ebook_reader_screen.dart';
import 'loan_duration_screen.dart';

class BookDetailScreen extends StatelessWidget {
  final BookModel book;
  final AppStateProvider appState;

  const BookDetailScreen({
    super.key,
    required this.book,
    required this.appState,
  });

  @override
  Widget build(BuildContext context) {
    final isAvailable = book.isAvailable;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Detail Buku',
          style: AppTypography.headlineSmall.copyWith(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, color: AppColors.textPrimary),
            tooltip: 'Bagikan',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Tautan buku disalin ke papan klip')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.bookmark_border_rounded, color: AppColors.textPrimary),
            tooltip: 'Simpan',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Buku ditambahkan ke koleksi favorit')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Card: Cover & Key Metadata
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
                boxShadow: AppColors.softShadow,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Book Cover
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 110,
                      height: 160,
                      child: Image.network(
                        book.coverUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: AppColors.primaryContainer,
                          child: const Icon(Icons.book, size: 40, color: Colors.white70),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Metadata Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StatusBadge.bookAvailability(book),
                        const SizedBox(height: 8),
                        Text(
                          book.title,
                          style: AppTypography.headlineSmall.copyWith(
                            fontWeight: FontWeight.bold,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          book.author,
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.accentSky,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.star_rounded, size: 18, color: Color(0xFFFBBF24)),
                            const SizedBox(width: 4),
                            Text(
                              book.rating.toStringAsFixed(1),
                              style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '• ${book.pageCount} Hal.',
                              style: AppTypography.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Availability & Stock Specs Grid
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Informasi Ketersediaan & Koleksi',
                    style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSpecTile(
                          icon: Icons.inventory_2_outlined,
                          label: 'Eksemplar Fisik',
                          value: '${book.availableCopies} dari ${book.totalCopies} Ada',
                          color: book.availableCopies > 0 ? AppColors.success : AppColors.danger,
                        ),
                      ),
                      Container(width: 1, height: 40, color: AppColors.border),
                      Expanded(
                        child: _buildSpecTile(
                          icon: Icons.payments_outlined,
                          label: 'Biaya Pemeliharaan',
                          value: 'Rp ${book.loanFee}',
                          color: AppColors.primaryNavy,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24, color: AppColors.border),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSpecTile(
                          icon: Icons.business_outlined,
                          label: 'Penerbit & Tahun',
                          value: '${book.publisher} (${book.year})',
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Container(width: 1, height: 40, color: AppColors.border),
                      Expanded(
                        child: _buildSpecTile(
                          icon: Icons.qr_code_outlined,
                          label: 'Nomor ISBN',
                          value: book.isbn,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Book Description / Synopsis
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sinopsis & Ringkasan Buku',
                    style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    book.description,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Borrowing Guidelines Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, size: 20, color: AppColors.accentSky),
                      const SizedBox(width: 8),
                      Text(
                        'Tata Tertib Peminjaman',
                        style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '• Peminjaman memerlukan verifikasi pembayaran biaya layanan.\n'
                    '• Kode akses unik wajib ditunjukkan saat pengambilan fisik.\n'
                    '• Batas pengembalian dihitung sejak buku diserahkan petugas.\n'
                    '• Denda keterlambatan sebesar Rp 1.000/hari dihitung otomatis.',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            if (book.isEbook) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.accentLight.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.accentSky.withValues(alpha: 0.5)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.menu_book_rounded, color: AppColors.primaryNavy, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Versi Buku Digital (E-Book)',
                          style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      appState.canReadEbook(book)
                          ? 'Anda memiliki hak akses aktif untuk membaca E-Book ini.'
                          : 'Akses E-Book tersedia setelah pengajuan peminjaman disetujui dan lunas.',
                      style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    CustomButton(
                      text: appState.canReadEbook(book) ? 'Baca E-Book Sekarang' : 'Akses E-Book Terkunci',
                      icon: appState.canReadEbook(book) ? Icons.chrome_reader_mode_rounded : Icons.lock_outline_rounded,
                      variant: ButtonVariant.secondary,
                      onPressed: () {
                        if (appState.canReadEbook(book)) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EbookReaderScreen(book: book, appState: appState),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Ajukan peminjaman & selesaikan pembayaran untuk membuka E-Book ini.'),
                              backgroundColor: AppColors.warning,
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      // Sticky Bottom Action Bar
      bottomSheet: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
          boxShadow: AppColors.cardShadow,
        ),
        child: SafeArea(
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Biaya Layanan',
                    style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                  ),
                  Text(
                    'Rp ${book.loanFee}',
                    style: AppTypography.headlineSmall.copyWith(
                      color: AppColors.primaryNavy,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 20),
              Expanded(
                child: CustomButton(
                  text: isAvailable ? 'Ajukan Peminjaman' : 'Stok Buku Habis',
                  icon: isAvailable ? Icons.arrow_forward_rounded : Icons.block_rounded,
                  variant: isAvailable ? ButtonVariant.primary : ButtonVariant.outlined,
                  onPressed: isAvailable
                      ? () {
                          appState.startBorrowWorkflow(book);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LoanDurationScreen(
                                book: book,
                                appState: appState,
                              ),
                            ),
                          );
                        }
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpecTile({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTypography.labelSmall.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.titleMedium.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
