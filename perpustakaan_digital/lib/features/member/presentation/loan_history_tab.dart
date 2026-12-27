import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/models/loan_model.dart';
import '../../../core/services/app_state_provider.dart';
import 'access_code_screen.dart';
import 'payment_status_screen.dart';

class MemberLoansTab extends StatefulWidget {
  final AppStateProvider appState;

  const MemberLoansTab({super.key, required this.appState});

  @override
  State<MemberLoansTab> createState() => _MemberLoansTabState();
}

class _MemberLoansTabState extends State<MemberLoansTab> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allLoans = widget.appState.memberLoans;

    final activeLoans = allLoans
        .where((l) =>
            l.status == LoanStatus.requested ||
            l.status == LoanStatus.approved ||
            l.status == LoanStatus.ready_for_pickup ||
            l.status == LoanStatus.borrowed)
        .toList();

    final completedLoans = allLoans
        .where((l) => l.status == LoanStatus.returned)
        .toList();

    final otherLoans = allLoans
        .where((l) =>
            l.status == LoanStatus.rejected ||
            l.status == LoanStatus.cancelled ||
            l.status == LoanStatus.overdue)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppHeader(
        title: 'Pinjaman Saya',
        subtitle: 'Riwayat & Tiket Akses Aktif',
        showBack: false,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelStyle: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.bold),
          tabs: [
            Tab(text: 'Aktif (${activeLoans.length})'),
            Tab(text: 'Selesai (${completedLoans.length})'),
            Tab(text: 'Lainnya (${otherLoans.length})'),
          ],
        ),
        bottomHeight: 48,
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildLoanList(activeLoans, 'Belum Ada Pinjaman Aktif', 'Ajukan peminjaman buku dari katalog perpustakaan untuk mulai membaca.'),
          _buildLoanList(completedLoans, 'Belum Ada Riwayat Selesai', 'Buku yang sudah dikembalikan akan tercatat rapi di sini.'),
          _buildLoanList(otherLoans, 'Tidak Ada Pinjaman Ditolak/Terlambat', 'Semua riwayat peminjaman Anda dalam kondisi baik.'),
        ],
      ),
    );
  }

  Widget _buildLoanList(List<LoanModel> loans, String emptyTitle, String emptyDesc) {
    if (loans.isEmpty) {
      return EmptyStateView(
        icon: Icons.bookmark_border_rounded,
        title: emptyTitle,
        message: emptyDesc,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: loans.length,
      itemBuilder: (context, index) {
        final loan = loans[index];
        final accessCode = widget.appState.getAccessCodeByLoanId(loan.loanId);
        final payment = widget.appState.getPaymentByLoanId(loan.loanId);

        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
            boxShadow: AppColors.softShadow,
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Meta row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'ID: ${loan.loanId}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.accentSky,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusBadge.loanStatus(loan.status),
                  ],
                ),
                const Divider(height: 16, color: AppColors.border),
                // Book Info
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        loan.bookCoverUrl,
                        width: 54,
                        height: 74,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 54,
                          height: 74,
                          color: AppColors.primaryContainer,
                          child: const Icon(Icons.book, color: Colors.white70),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            loan.bookTitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Penulis: ${loan.bookAuthor}',
                            style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Durasi: ${loan.durationDays} Hari${loan.dueAt != null ? " • Batas: ${loan.dueAt!.day}/${loan.dueAt!.month}/${loan.dueAt!.year}" : ""}',
                            style: AppTypography.labelSmall.copyWith(color: AppColors.primaryNavy),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Action Buttons based on status
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (loan.status == LoanStatus.ready_for_pickup && accessCode != null) ...[
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        icon: const Icon(Icons.qr_code_2_rounded, size: 16),
                        label: const Text('Buka Tiket Akses', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AccessCodeScreen(
                                accessCode: accessCode,
                                loan: loan,
                                appState: widget.appState,
                              ),
                            ),
                          );
                        },
                      ),
                    ] else if (loan.status == LoanStatus.borrowed || loan.status == LoanStatus.overdue) ...[
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.success,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        icon: const Icon(Icons.assignment_return_rounded, size: 16),
                        label: const Text('Ajukan Pengembalian', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Konfirmasi Pengembalian'),
                              content: Text('Ajukan pengembalian buku "${loan.bookTitle}" sekarang?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text('Batal'),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    widget.appState.returnBook(loan.loanId);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Pengembalian buku berhasil dicatat!'),
                                        backgroundColor: AppColors.success,
                                      ),
                                    );
                                  },
                                  child: const Text('Kembalikan'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ] else ...[
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          side: const BorderSide(color: AppColors.border),
                        ),
                        icon: const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.primaryNavy),
                        label: const Text('Rincian Transaksi', style: TextStyle(fontSize: 12, color: AppColors.primaryNavy)),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PaymentStatusScreen(
                                loan: loan,
                                payment: payment,
                                appState: widget.appState,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
