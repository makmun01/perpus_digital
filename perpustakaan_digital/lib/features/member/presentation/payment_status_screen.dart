import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/models/loan_model.dart';
import '../../../core/models/payment_model.dart';
import '../../../core/services/app_state_provider.dart';
import 'access_code_screen.dart';
import 'member_main_layout.dart';

class PaymentStatusScreen extends StatefulWidget {
  final LoanModel loan;
  final PaymentModel? payment;
  final AppStateProvider appState;

  const PaymentStatusScreen({
    super.key,
    required this.loan,
    this.payment,
    required this.appState,
  });

  @override
  State<PaymentStatusScreen> createState() => _PaymentStatusScreenState();
}

class _PaymentStatusScreenState extends State<PaymentStatusScreen> {
  @override
  void initState() {
    super.initState();
    widget.appState.addListener(_onStateChange);
  }

  @override
  void dispose() {
    widget.appState.removeListener(_onStateChange);
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final loan = widget.appState.getLoanById(widget.loan.loanId) ?? widget.loan;
    final payment = widget.appState.getPaymentByLoanId(loan.loanId) ?? widget.payment;

    final isPaid = payment?.status == PaymentStatus.paid;
    final isPending = payment?.status == PaymentStatus.pending_verification;
    final isRejected = payment?.status == PaymentStatus.rejected;
    final accessCode = widget.appState.getAccessCodeByLoanId(loan.loanId);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppHeader(
        title: 'Status Pembayaran',
        subtitle: 'ID Transaksi: ${payment?.paymentId ?? "-"}',
        onBack: () {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) => MemberMainLayout(appState: widget.appState),
            ),
            (route) => false,
          );
        },
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
        child: Column(
          children: [
            // Status Visual Indicator
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
                boxShadow: AppColors.softShadow,
              ),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: isPaid
                          ? AppColors.successLight
                          : (isRejected ? AppColors.dangerLight : AppColors.accentLight),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isPaid
                          ? Icons.check_circle_rounded
                          : (isRejected ? Icons.cancel_rounded : Icons.hourglass_top_rounded),
                      size: 40,
                      color: isPaid
                          ? AppColors.success
                          : (isRejected ? AppColors.danger : AppColors.accentSky),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isPaid
                        ? 'Pembayaran Berhasil Diverifikasi!'
                        : (isRejected
                            ? 'Verifikasi Pembayaran Ditolak'
                            : 'Menunggu Verifikasi Petugas'),
                    textAlign: TextAlign.center,
                    style: AppTypography.headlineSmall.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isPaid
                        ? 'Kewajiban biaya telah lunas. Tiket kode akses pengambilan buku Anda telah diterbitkan secara resmi.'
                        : (isRejected
                            ? 'Bukti transaksi tidak valid atau belum masuk ke rekening perpustakaan.'
                            : 'Petugas sedang mencocokkan pembayaran Anda. Halaman ini akan diperbarui otomatis setelah disetujui.'),
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (payment != null) StatusBadge.paymentStatus(payment.status),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Transaction Detail Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ringkasan Transaksi',
                    style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),
                  _buildDataRow('ID Pinjaman', loan.loanId),
                  const Divider(height: 16, color: AppColors.border),
                  _buildDataRow('Buku yang Dipinjam', loan.bookTitle),
                  const Divider(height: 16, color: AppColors.border),
                  _buildDataRow('Metode Pembayaran', payment?.methodDisplayName ?? 'QRIS'),
                  const Divider(height: 16, color: AppColors.border),
                  _buildDataRow('Total Nominal', 'Rp ${payment?.totalAmount ?? 6000}', isBold: true),
                  if (isPaid && payment?.verifiedBy != null) ...[
                    const Divider(height: 16, color: AppColors.border),
                    _buildDataRow('Diverifikasi Oleh', payment!.verifiedBy!),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Demo Helper / Quick Verification Action for review
            if (isPending) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.accentLightBlue.withValues(alpha: 0.5)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.touch_app_rounded, color: AppColors.accentSky, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Simulasi Persetujuan (Evaluasi Cepat)',
                          style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Untuk menguji alur terbitnya kode akses, Anda dapat langsung menekan tombol simulasi verifikasi di bawah ini, atau login sebagai admin untuk menyetujuinya.',
                      style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    CustomButton(
                      text: 'Simulasikan Admin Menyetujui Pembayaran',
                      icon: Icons.verified_user_rounded,
                      variant: ButtonVariant.secondary,
                      onPressed: () {
                        if (payment != null) {
                          widget.appState.verifyPayment(
                            payment.paymentId,
                            isApproved: true,
                            note: 'Verifikasi instan via demo evaluasi',
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Pembayaran berhasil diverifikasi! Kode akses telah dibuat.'),
                              backgroundColor: AppColors.success,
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
      bottomSheet: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
          boxShadow: AppColors.cardShadow,
        ),
        child: SafeArea(
          child: isPaid && accessCode != null
              ? CustomButton(
                  text: 'Lihat Tiket & Kode Akses',
                  icon: Icons.qr_code_2_rounded,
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
                )
              : CustomButton(
                  text: 'Kembali ke Beranda Utama',
                  variant: ButtonVariant.outlined,
                  icon: Icons.home_rounded,
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MemberMainLayout(appState: widget.appState),
                      ),
                      (route) => false,
                    );
                  },
                ),
        ),
      ),
    );
  }

  Widget _buildDataRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
