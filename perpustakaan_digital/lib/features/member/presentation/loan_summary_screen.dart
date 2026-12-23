import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/models/book_model.dart';
import '../../../core/services/app_state_provider.dart';
import 'payment_method_screen.dart';

class LoanSummaryScreen extends StatelessWidget {
  final BookModel book;
  final AppStateProvider appState;
  final int durationDays;
  final DateTime dueDate;

  const LoanSummaryScreen({
    super.key,
    required this.book,
    required this.appState,
    required this.durationDays,
    required this.dueDate,
  });

  String _formatDate(DateTime dt) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final user = appState.currentUser;
    const adminFee = 1000;
    final totalCost = book.loanFee + adminFee;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppHeader(
        title: 'Ringkasan Peminjaman',
        subtitle: 'Langkah 2 dari 4 • Tinjau Data & Biaya',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Borrowing Book Info Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
                boxShadow: AppColors.softShadow,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      book.coverUrl,
                      width: 64,
                      height: 88,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 64,
                        height: 88,
                        color: AppColors.primaryContainer,
                        child: const Icon(Icons.book, color: Colors.white70),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.accentLight,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            book.category,
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.accentSky,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          book.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Oleh ${book.author}',
                          style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Loan Parameters Summary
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
                    'Detail Peminjaman',
                    style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildSummaryRow('Durasi Pinjam', '$durationDays Hari'),
                  const Divider(height: 16, color: AppColors.border),
                  _buildSummaryRow('Tanggal Pengajuan', _formatDate(DateTime.now())),
                  const Divider(height: 16, color: AppColors.border),
                  _buildSummaryRow(
                    'Batas Jatuh Tempo',
                    _formatDate(dueDate),
                    highlightColor: AppColors.primaryNavy,
                    isBold: true,
                  ),
                  const Divider(height: 16, color: AppColors.border),
                  _buildSummaryRow('Lokasi Pengambilan', 'Meja Layanan Perpustakaan'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Borrower Profile Confirmation Card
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
                    'Data Identitas Peminjam',
                    style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildSummaryRow('Nama Anggota', user.name),
                  const Divider(height: 16, color: AppColors.border),
                  _buildSummaryRow('No. Anggota', user.memberNumber),
                  const Divider(height: 16, color: AppColors.border),
                  _buildSummaryRow('Email Terdaftar', user.email),
                  const Divider(height: 16, color: AppColors.border),
                  _buildSummaryRow('Nomor WhatsApp', user.phone),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Cost Breakdown Card (FR-05)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.accentLightBlue.withValues(alpha: 0.5)),
                boxShadow: AppColors.softShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.receipt_long_rounded, color: AppColors.accentSky, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Rincian Biaya Layanan',
                        style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _buildSummaryRow('Biaya Sewa / Pemeliharaan', 'Rp ${book.loanFee}'),
                  const SizedBox(height: 8),
                  _buildSummaryRow('Biaya Platform & Administrasi', 'Rp $adminFee'),
                  const Divider(height: 24, color: AppColors.border, thickness: 1.2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Pembayaran',
                        style: AppTypography.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Rp $totalCost',
                        style: AppTypography.headlineSmall.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryNavy,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
          boxShadow: AppColors.cardShadow,
        ),
        child: SafeArea(
          child: CustomButton(
            text: 'Pilih Metode Pembayaran',
            icon: Icons.payment_rounded,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PaymentMethodScreen(
                    book: book,
                    appState: appState,
                    durationDays: durationDays,
                    totalCost: totalCost,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    Color? highlightColor,
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: AppTypography.bodyMedium.copyWith(
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: highlightColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
