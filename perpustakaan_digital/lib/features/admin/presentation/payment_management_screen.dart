import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/models/payment_model.dart';
import '../../../core/services/app_state_provider.dart';

class PaymentManagementScreen extends StatefulWidget {
  final AppStateProvider appState;
  final VoidCallback onNavigateToVerification;

  const PaymentManagementScreen({
    super.key,
    required this.appState,
    required this.onNavigateToVerification,
  });

  @override
  State<PaymentManagementScreen> createState() => _PaymentManagementScreenState();
}

class _PaymentManagementScreenState extends State<PaymentManagementScreen> {
  String _selectedFilter = 'all';

  String _formatDateTime(DateTime dt) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}, $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final allPayments = widget.appState.allPayments;
    final payments = allPayments.where((p) {
      if (_selectedFilter == 'pending') return p.status == PaymentStatus.pending_verification;
      if (_selectedFilter == 'paid') return p.status == PaymentStatus.paid;
      if (_selectedFilter == 'unpaid') return p.status == PaymentStatus.unpaid;
      return true;
    }).toList();

    final pendingCount = allPayments.where((p) => p.status == PaymentStatus.pending_verification).length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title & Header Action
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Manajemen Keuangan & Pembayaran',
                      style: AppTypography.displayMedium.copyWith(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Rekapitulasi transaksi biaya sewa, biaya platform, dan verifikasi manual kas perpustakaan.',
                      style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
                if (pendingCount > 0)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.warning,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.pending_actions_rounded, size: 18),
                    label: Text('Verifikasi $pendingCount Tertunda'),
                    onPressed: widget.onNavigateToVerification,
                  ),
              ],
            ),
            const SizedBox(height: 20),

            // Filter chips
            Row(
              children: [
                _buildFilterChip('all', 'Semua (${allPayments.length})'),
                const SizedBox(width: 8),
                _buildFilterChip('pending', 'Menunggu Verifikasi ($pendingCount)'),
                const SizedBox(width: 8),
                _buildFilterChip('paid', 'Lunas (${allPayments.where((p) => p.status == PaymentStatus.paid).length})'),
                const SizedBox(width: 8),
                _buildFilterChip('unpaid', 'Belum Dibayar (${allPayments.where((p) => p.status == PaymentStatus.unpaid).length})'),
              ],
            ),
            const SizedBox(height: 20),

            // Payments List Card
            payments.isEmpty
                ? const EmptyStateView(
                    icon: Icons.payments_outlined,
                    title: 'Tidak Ada Catatan Pembayaran',
                    message: 'Tidak ada data pembayaran yang sesuai dengan filter yang dipilih.',
                  )
                : Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                      boxShadow: AppColors.softShadow,
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: payments.length,
                      separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.border),
                      itemBuilder: (context, index) {
                        final payment = payments[index];
                        final isPending = payment.status == PaymentStatus.pending_verification;

                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  payment.method == PaymentMethod.qris
                                      ? Icons.qr_code_scanner_rounded
                                      : (payment.method == PaymentMethod.bank_transfer
                                          ? Icons.account_balance_rounded
                                          : Icons.point_of_sale_rounded),
                                  color: AppColors.primaryNavy,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                flex: 3,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          payment.paymentId,
                                          style: AppTypography.labelSmall.copyWith(
                                            color: AppColors.accentSky,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '• Pinjaman: ${payment.loanId}',
                                          style: AppTypography.bodySmall.copyWith(fontSize: 11),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'Peminjam: ${payment.userName}',
                                      style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Metode: ${payment.methodDisplayName}',
                                      style: AppTypography.bodySmall,
                                    ),
                                    Text(
                                      'Diajukan: ${_formatDateTime(payment.createdAt)}',
                                      style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 14),
                              // Amount column
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'Rp ${payment.totalAmount}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primaryNavy,
                                    ),
                                  ),
                                  Text(
                                    '(Sewa: Rp ${payment.amount} + Admin: Rp ${payment.adminFee})',
                                    style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted, fontSize: 10),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 16),
                              StatusBadge.paymentStatus(payment.status),
                              const SizedBox(width: 12),
                              if (isPending) ...[
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  onPressed: widget.onNavigateToVerification,
                                  child: const Text('Tinjau', style: TextStyle(fontSize: 12)),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String key, String label) {
    final isSelected = _selectedFilter == key;
    return FilterChip(
      selected: isSelected,
      label: Text(label),
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textPrimary,
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
      ),
      showCheckmark: false,
      onSelected: (_) => setState(() => _selectedFilter = key),
    );
  }
}
