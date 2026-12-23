import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/services/app_state_provider.dart';
import 'add_book_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  final AppStateProvider appState;
  final void Function(int) onNavigateToTab;

  const AdminDashboardScreen({
    super.key,
    required this.appState,
    required this.onNavigateToTab,
  });

  void _showValidateCodeDialog(BuildContext context) {
    final controller = TextEditingController(text: 'LIB-8924-XQ');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Validasi Kode Akses Pengambilan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Masukkan kode akses tiket peminjaman yang ditunjukkan oleh anggota saat mengambil buku fisik:',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Kode Akses (misal: LIB-8924-XQ)',
                prefixIcon: Icon(Icons.qr_code_2_rounded),
              ),
              textCapitalization: TextCapitalization.characters,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              final code = controller.text.trim();
              Navigator.pop(ctx);
              final success = appState.validateAndHandoverBook(code);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    success
                        ? 'Kode $code VALID! Buku telah diserahkan & status berubah menjadi Dipinjam.'
                        : 'Kode $code TIDAK VALID atau telah kedaluwarsa/digunakan.',
                  ),
                  backgroundColor: success ? AppColors.success : AppColors.danger,
                ),
              );
            },
            child: const Text('Validasi & Serahkan Buku', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalCopies = appState.totalBooksCount;
    final availableCopies = appState.availableBooksCount;
    final activeLoans = appState.activeLoansCount;
    final pendingPayments = appState.pendingPaymentsCount;
    final recentLoans = appState.allLoans.take(5).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dashboard Operasional',
                      style: AppTypography.displayMedium.copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ringkasan statistik perputaran koleksi dan transaksi perpustakaan.',
                      style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                  label: const Text('Validasi Tiket'),
                  onPressed: () => _showValidateCodeDialog(context),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Metric Summary Cards Grid
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 700;
                final crossAxisCount = isWide ? 4 : 2;

                return GridView.count(
                  crossAxisCount: crossAxisCount,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: isWide ? 1.5 : 1.3,
                  children: [
                    _buildMetricCard(
                      title: 'Total Koleksi',
                      value: '$totalCopies',
                      subtitle: '${appState.allBooks.length} Judul Buku',
                      icon: Icons.menu_book_rounded,
                      color: AppColors.primaryNavy,
                      onTap: () => onNavigateToTab(1),
                    ),
                    _buildMetricCard(
                      title: 'Stok Tersedia',
                      value: '$availableCopies',
                      subtitle: 'Siap Dipinjam',
                      icon: Icons.inventory_2_outlined,
                      color: AppColors.success,
                      onTap: () => onNavigateToTab(2),
                    ),
                    _buildMetricCard(
                      title: 'Pinjaman Aktif',
                      value: '$activeLoans',
                      subtitle: 'Sedang Dipinjam Anggota',
                      icon: Icons.assignment_turned_in_outlined,
                      color: AppColors.accentSky,
                      onTap: () => onNavigateToTab(3),
                    ),
                    _buildMetricCard(
                      title: 'Verifikasi Bayar',
                      value: '$pendingPayments',
                      subtitle: 'Menunggu Persetujuan',
                      icon: Icons.pending_actions_rounded,
                      color: AppColors.warning,
                      onTap: () => onNavigateToTab(5),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 28),

            // Quick Actions Row
            Text(
              'Aksi Cepat Pengelola',
              style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildQuickActionCard(
                    title: 'Tambah Buku Baru',
                    desc: 'Input judul, pengarang, ISBN, & eksemplar',
                    icon: Icons.add_circle_outline_rounded,
                    color: AppColors.primary,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddBookScreen(appState: appState),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _buildQuickActionCard(
                    title: 'Verifikasi Pembayaran',
                    desc: 'Tinjau bukti transfer & terbitkan kode akses',
                    icon: Icons.verified_user_outlined,
                    color: AppColors.warningDark,
                    onTap: () => onNavigateToTab(5),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _buildQuickActionCard(
                    title: 'Validasi Tiket Anggota',
                    desc: 'Scan atau ketik kode tiket saat serah terima buku',
                    icon: Icons.qr_code_2_rounded,
                    color: AppColors.accentSky,
                    onTap: () => _showValidateCodeDialog(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Recent Loan Requests Table / List
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
                boxShadow: AppColors.softShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Aktivitas Peminjaman Terkini',
                        style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                      ),
                      TextButton(
                        onPressed: () => onNavigateToTab(3),
                        child: const Text('Lihat Semua Peminjaman'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: recentLoans.length,
                    separatorBuilder: (_, __) => const Divider(height: 20, color: AppColors.border),
                    itemBuilder: (context, index) {
                      final loan = recentLoans[index];
                      return Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.network(
                              loan.bookCoverUrl,
                              width: 40,
                              height: 54,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 40,
                                height: 54,
                                color: AppColors.primaryContainer,
                                child: const Icon(Icons.book, size: 20, color: Colors.white),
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
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Peminjam: ${loan.userName} • ID: ${loan.loanId}',
                                  style: AppTypography.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          StatusBadge.loanStatus(loan.status),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.softShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600)),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(icon, color: color, size: 20),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTypography.labelSmall.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionCard({
    required String title,
    required String desc,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTypography.titleMedium.copyWith(fontSize: 13, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(desc, style: AppTypography.bodySmall.copyWith(fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
