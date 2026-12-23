import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/models/loan_model.dart';
import '../../../core/models/payment_model.dart';
import '../../../core/services/app_state_provider.dart';
import 'payment_status_screen.dart';

class PaymentInstructionScreen extends StatefulWidget {
  final LoanModel loan;
  final PaymentModel payment;
  final AppStateProvider appState;

  const PaymentInstructionScreen({
    super.key,
    required this.loan,
    required this.payment,
    required this.appState,
  });

  @override
  State<PaymentInstructionScreen> createState() => _PaymentInstructionScreenState();
}

class _PaymentInstructionScreenState extends State<PaymentInstructionScreen> {
  final TextEditingController _noteController = TextEditingController();
  bool _hasUploadedProof = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _handleConfirmPayment() {
    setState(() => _isSubmitting = true);
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) {
        setState(() => _isSubmitting = false);
        widget.appState.submitPaymentProof(
          widget.payment.paymentId,
          note: _noteController.text.trim().isNotEmpty
              ? _noteController.text.trim()
              : 'Pembayaran telah dilakukan via ${widget.payment.methodDisplayName}',
        );

        final updatedPayment = widget.appState.getPaymentByLoanId(widget.loan.loanId) ?? widget.payment;
        final updatedLoan = widget.appState.getLoanById(widget.loan.loanId) ?? widget.loan;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => PaymentStatusScreen(
              loan: updatedLoan,
              payment: updatedPayment,
              appState: widget.appState,
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppHeader(
        title: 'Instruksi Pembayaran',
        subtitle: 'Langkah 4 dari 4 • Selesaikan Transaksi',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Total Payment Box
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primaryNavy, AppColors.primaryContainer],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: AppColors.softShadow,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Biaya Layanan',
                        style: AppTypography.bodySmall.copyWith(color: AppColors.accentLight),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Rp ${widget.payment.totalAmount}',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'ID Pinjaman: ${widget.loan.loanId}',
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.accentLightBlue,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.payment_rounded,
                      color: AppColors.accentLightBlue,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Instruction Content by Method
            if (widget.payment.method == PaymentMethod.qris)
              _buildQrisSection()
            else if (widget.payment.method == PaymentMethod.bank_transfer)
              _buildTransferSection()
            else
              _buildCashSection(),

            const SizedBox(height: 24),

            // Upload Proof / Confirmation Section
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
                    'Konfirmasi Bukti Pembayaran',
                    style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Unggah tangkapan layar struk transfer atau simulasikan konfirmasi pembayaran Anda.',
                    style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 14),

                  // Upload button / card
                  Material(
                    color: _hasUploadedProof ? AppColors.successLight : AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        setState(() {
                          _hasUploadedProof = true;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Bukti transfer berhasil dilampirkan (struk_transfer.png)'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _hasUploadedProof ? AppColors.success : AppColors.border,
                            style: _hasUploadedProof ? BorderStyle.solid : BorderStyle.solid,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _hasUploadedProof ? Icons.check_circle_rounded : Icons.cloud_upload_outlined,
                              color: _hasUploadedProof ? AppColors.successDark : AppColors.primaryNavy,
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              _hasUploadedProof
                                  ? 'Bukti Terlampir: struk_transfer_2026.jpg'
                                  : 'Pilih File Bukti Pembayaran',
                              style: AppTypography.labelLarge.copyWith(
                                color: _hasUploadedProof ? AppColors.successDark : AppColors.primaryNavy,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Note text field
                  CustomTextField(
                    label: 'Catatan Transaksi (Opsional)',
                    hintText: 'Misal: Transfer a.n Dimas Pratama via BCA',
                    controller: _noteController,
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
            text: 'Saya Sudah Membayar',
            icon: Icons.check_circle_outline_rounded,
            isLoading: _isSubmitting,
            onPressed: _handleConfirmPayment,
          ),
        ),
      ),
    );
  }

  Widget _buildQrisSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Scan QRIS Perpustakaan',
                style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.accentLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'NMID: ID102938475',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.accentSky,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // QR Image Simulator
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border, width: 2),
              boxShadow: AppColors.softShadow,
            ),
            child: Column(
              children: [
                QrImageView(
                  data: 'QRIS-PERPUSTAKAAN|${widget.payment.paymentId}|${widget.loan.loanId}|RP${widget.payment.totalAmount}',
                  version: QrVersions.auto,
                  size: 190,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: AppColors.primaryNavy,
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: AppColors.primaryNavy,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'PERPUSTAKAAN DIGITAL RESMI',
                  style: AppTypography.labelSmall.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                    color: AppColors.primaryNavy,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Buka aplikasi m-Banking atau E-Wallet apa saja, arahkan kamera ke kode QR di atas.',
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildTransferSection() {
    return Container(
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
            'Nomor Rekening Tujuan',
            style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          _buildBankTile('Bank Central Asia (BCA)', '8923-0192-3841', 'a.n Perpustakaan Digital'),
          const SizedBox(height: 10),
          _buildBankTile('Bank Mandiri', '137-00-1928374-1', 'a.n Perpustakaan Digital'),
          const SizedBox(height: 10),
          _buildBankTile('Bank BNI', '028-394-1928', 'a.n Perpustakaan Digital'),
        ],
      ),
    );
  }

  Widget _buildBankTile(String bank, String accNo, String accName) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(bank, style: AppTypography.labelMedium.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(
                accNo,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  color: AppColors.primaryNavy,
                ),
              ),
              Text(accName, style: AppTypography.bodySmall.copyWith(fontSize: 11)),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.copy_rounded, color: AppColors.accentSky, size: 20),
            tooltip: 'Salin Nomor Rekening',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Nomor rekening $bank ($accNo) berhasil disalin!')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCashSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on_rounded, color: AppColors.accentSky, size: 22),
              const SizedBox(width: 8),
              Text(
                'Pembayaran Tunai di Loket',
                style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Silakan kunjungi Meja Layanan Perpustakaan Gedung A Lantai 1 saat mengambil buku. Pembayaran tunai akan langsung dicatat dan diverifikasi di tempat oleh petugas.',
            style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary, height: 1.5),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.warningLight,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.warning),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_rounded, color: AppColors.warningDark, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Mohon siapkan uang pas sebesar Rp ${widget.payment.totalAmount} untuk mempermudah transaksi.',
                    style: AppTypography.bodySmall.copyWith(color: AppColors.warningDark),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
