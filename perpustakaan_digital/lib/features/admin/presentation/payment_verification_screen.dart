import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/models/payment_model.dart';
import '../../../core/services/app_state_provider.dart';

class PaymentVerificationScreen extends StatefulWidget {
  final AppStateProvider appState;

  const PaymentVerificationScreen({super.key, required this.appState});

  @override
  State<PaymentVerificationScreen> createState() => _PaymentVerificationScreenState();
}

class _PaymentVerificationScreenState extends State<PaymentVerificationScreen> {
  void _showRejectDialog(PaymentModel payment) {
    final noteController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tolak Verifikasi Pembayaran'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tolak transaksi pembayaran dari ${payment.userName} (ID: ${payment.paymentId})?'),
            const SizedBox(height: 12),
            TextField(
              controller: noteController,
              decoration: const InputDecoration(
                labelText: 'Alasan Penolakan',
                hintText: 'Misal: Bukti transfer tidak terbaca / mutasi tidak ditemukan',
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              Navigator.pop(ctx);
              widget.appState.verifyPayment(
                payment.paymentId,
                isApproved: false,
                note: noteController.text.trim().isNotEmpty
                    ? noteController.text.trim()
                    : 'Bukti pembayaran tidak sah atau mutasi tidak ditemukan.',
              );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Pembayaran ${payment.paymentId} ditolak.'),
                  backgroundColor: AppColors.danger,
                ),
              );
            },
            child: const Text('Tolak Pembayaran', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _handleApprove(PaymentModel payment) {
    widget.appState.verifyPayment(
      payment.paymentId,
      isApproved: true,
      note: 'Diverifikasi sah oleh admin perpustakaan.',
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Pembayaran ${payment.paymentId} BERHASIL DIVERIFIKASI! Kode akses pengambilan buku telah otomatis terbit untuk anggota ${payment.userName}.',
        ),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingPayments = widget.appState.pendingVerificationPayments;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'Verifikasi Pembayaran Masuk',
              style: AppTypography.displayMedium.copyWith(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Tinjau bukti transaksi dari anggota. Kode akses peminjaman hanya akan diterbitkan setelah pembayaran disetujui lunas.',
              style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),

            pendingPayments.isEmpty
                ? const EmptyStateView(
                    icon: Icons.check_circle_outline_rounded,
                    title: 'Semua Pembayaran Telah Terverifikasi!',
                    message: 'Tidak ada antrean pembayaran yang menunggu konfirmasi saat ini.',
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: pendingPayments.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 20),
                    itemBuilder: (context, index) {
                      final payment = pendingPayments[index];
                      final loan = widget.appState.getLoanById(payment.loanId);

                      return Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                          boxShadow: AppColors.softShadow,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Top Bar
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'ID Transaksi: ${payment.paymentId}',
                                      style: AppTypography.titleMedium.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primaryNavy,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      '(Pinjaman: ${payment.loanId})',
                                      style: AppTypography.bodySmall,
                                    ),
                                  ],
                                ),
                                StatusBadge.paymentStatus(payment.status),
                              ],
                            ),
                            const Divider(height: 24, color: AppColors.border),

                            // Main Details Row
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Left Details
                                Expanded(
                                  flex: 3,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _buildInfoRow('Nama Anggota', payment.userName),
                                      const SizedBox(height: 8),
                                      _buildInfoRow('Buku Dipinjam', loan?.bookTitle ?? '-'),
                                      const SizedBox(height: 8),
                                      _buildInfoRow('Metode Bayar', payment.methodDisplayName),
                                      const SizedBox(height: 8),
                                      _buildInfoRow('Nominal Total', 'Rp ${payment.totalAmount}', isHighlight: true),
                                      const SizedBox(height: 8),
                                      _buildInfoRow('Catatan Anggota', payment.proofNote ?? 'Tidak ada catatan'),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 20),

                                // Right: Proof Preview Simulator
                                Expanded(
                                  flex: 2,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Bukti Struk Transfer',
                                        style: AppTypography.labelSmall.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Container(
                                        height: 120,
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceVariant,
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: AppColors.border),
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(10),
                                          child: payment.proofUrl != null
                                              ? Image.network(
                                                  payment.proofUrl!,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, __, ___) => const Center(
                                                    child: Icon(Icons.receipt_long_rounded, size: 36, color: AppColors.primary),
                                                  ),
                                                )
                                              : const Center(
                                                  child: Icon(Icons.receipt_long_rounded, size: 36, color: AppColors.primary),
                                                ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            // Action Buttons
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.danger,
                                    side: const BorderSide(color: AppColors.danger),
                                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  icon: const Icon(Icons.close_rounded, size: 18),
                                  label: const Text('Tolak Pembayaran'),
                                  onPressed: () => _showRejectDialog(payment),
                                ),
                                const SizedBox(width: 14),
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  icon: const Icon(Icons.check_rounded, size: 18),
                                  label: const Text(
                                    'Verifikasi & Terbitkan Kode Akses',
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  onPressed: () => _handleApprove(payment),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isHighlight = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: isHighlight ? FontWeight.w800 : FontWeight.w600,
              color: isHighlight ? AppColors.primaryNavy : AppColors.textPrimary,
              fontSize: isHighlight ? 16 : 14,
            ),
          ),
        ),
      ],
    );
  }
}
