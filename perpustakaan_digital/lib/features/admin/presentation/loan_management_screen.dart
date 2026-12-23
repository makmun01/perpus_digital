import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/models/loan_model.dart';
import '../../../core/services/app_state_provider.dart';

class LoanManagementScreen extends StatefulWidget {
  final AppStateProvider appState;

  const LoanManagementScreen({super.key, required this.appState});

  @override
  State<LoanManagementScreen> createState() => _LoanManagementScreenState();
}

class _LoanManagementScreenState extends State<LoanManagementScreen> {
  String _selectedStatus = 'all';

  String _formatDate(DateTime? dt) {
    if (dt == null) return '-';
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  void _showReturnDialog(LoanModel loan) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Catat Pengembalian Buku'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Konfirmasi bahwa anggota ${loan.userName} telah mengembalikan fisik buku:'),
            const SizedBox(height: 8),
            Text(
              loan.bookTitle,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Stok eksemplar di rak akan otomatis bertambah kembali 1 eksemplar setelah dikonfirmasi.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
            onPressed: () {
              Navigator.pop(ctx);
              widget.appState.returnBook(loan.loanId);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Buku "${loan.bookTitle}" berhasil dicatat kembali! Stok telah diperbarui.'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            child: const Text('Konfirmasi Buku Kembali', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allLoans = widget.appState.allLoans;
    final loans = allLoans.where((l) {
      if (_selectedStatus == 'requested') return l.status == LoanStatus.requested;
      if (_selectedStatus == 'ready') return l.status == LoanStatus.ready_for_pickup;
      if (_selectedStatus == 'borrowed') return l.status == LoanStatus.borrowed;
      if (_selectedStatus == 'returned') return l.status == LoanStatus.returned;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              'Manajemen Transaksi Peminjaman',
              style: AppTypography.displayMedium.copyWith(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Pantau sirkulasi peminjaman, serah terima buku, dan pengembalian koleksi.',
              style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),

            // Status Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('all', 'Semua Transaksi (${allLoans.length})'),
                  const SizedBox(width: 8),
                  _buildFilterChip('ready', 'Siap Diambil (${allLoans.where((l) => l.status == LoanStatus.ready_for_pickup).length})'),
                  const SizedBox(width: 8),
                  _buildFilterChip('borrowed', 'Sedang Dipinjam (${allLoans.where((l) => l.status == LoanStatus.borrowed).length})'),
                  const SizedBox(width: 8),
                  _buildFilterChip('returned', 'Selesai (${allLoans.where((l) => l.status == LoanStatus.returned).length})'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Loans List
            loans.isEmpty
                ? const EmptyStateView(
                    title: 'Tidak Ada Transaksi',
                    message: 'Tidak ada peminjaman dengan filter status yang dipilih.',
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
                      itemCount: loans.length,
                      separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.border),
                      itemBuilder: (context, index) {
                        final loan = loans[index];
                        final accessCode = widget.appState.getAccessCodeByLoanId(loan.loanId);

                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  loan.bookCoverUrl,
                                  width: 48,
                                  height: 66,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    width: 48,
                                    height: 66,
                                    color: AppColors.primaryContainer,
                                    child: const Icon(Icons.book, color: Colors.white70),
                                  ),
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
                                          loan.loanId,
                                          style: AppTypography.labelSmall.copyWith(
                                            color: AppColors.accentSky,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        if (accessCode != null) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                            decoration: BoxDecoration(
                                              color: AppColors.accentLight,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              'Tiket: ${accessCode.code}',
                                              style: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.primaryNavy,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      loan.bookTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Peminjam: ${loan.userName} • Durasi: ${loan.durationDays} Hari',
                                      style: AppTypography.bodySmall,
                                    ),
                                    Text(
                                      'Jatuh Tempo: ${_formatDate(loan.dueAt)}',
                                      style: AppTypography.labelSmall.copyWith(color: AppColors.textSecondary),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              StatusBadge.loanStatus(loan.status),
                              const SizedBox(width: 16),
                              // Conditional Action Button
                              if (loan.status == LoanStatus.borrowed) ...[
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  icon: const Icon(Icons.assignment_return_rounded, size: 16),
                                  label: const Text('Buku Kembali', style: TextStyle(fontSize: 12)),
                                  onPressed: () => _showReturnDialog(loan),
                                ),
                              ] else if (loan.status == LoanStatus.ready_for_pickup && accessCode != null) ...[
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  icon: const Icon(Icons.qr_code_2_rounded, size: 16, color: AppColors.accentSky),
                                  label: const Text('Validasi Tiket', style: TextStyle(fontSize: 12, color: AppColors.accentSky)),
                                  onPressed: () {
                                    final success = widget.appState.validateAndHandoverBook(accessCode.code);
                                    if (success) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Buku berhasil diserahkan kepada peminjam! Status: Sedang Dipinjam.'),
                                          backgroundColor: AppColors.success,
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ] else ...[
                                const Text('-', style: TextStyle(color: AppColors.textMuted)),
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
    final isSelected = _selectedStatus == key;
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
      onSelected: (_) => setState(() => _selectedStatus = key),
    );
  }
}
