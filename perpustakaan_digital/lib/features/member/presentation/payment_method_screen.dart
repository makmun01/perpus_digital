import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/models/book_model.dart';
import '../../../core/models/payment_model.dart';
import '../../../core/services/app_state_provider.dart';
import 'payment_instruction_screen.dart';

class PaymentMethodScreen extends StatefulWidget {
  final BookModel book;
  final AppStateProvider appState;
  final int durationDays;
  final int totalCost;

  const PaymentMethodScreen({
    super.key,
    required this.book,
    required this.appState,
    required this.durationDays,
    required this.totalCost,
  });

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  late PaymentMethod _selectedMethod;

  final List<Map<String, dynamic>> _methods = [
    {
      'method': PaymentMethod.qris,
      'title': 'QRIS Standar Nasional',
      'subtitle': 'Scan via BCA Mobile, GoPay, OVO, Dana, ShopeePay & semua bank.',
      'icon': Icons.qr_code_scanner_rounded,
      'tag': 'Instan & Otomatis',
    },
    {
      'method': PaymentMethod.bank_transfer,
      'title': 'Transfer Virtual Account / Bank',
      'subtitle': 'Transfer ke Rekening Resmi Perpustakaan (BCA / Mandiri / BNI).',
      'icon': Icons.account_balance_rounded,
      'tag': 'Verifikasi Cepat',
    },
    {
      'method': PaymentMethod.cash,
      'title': 'Bayar Tunai di Meja Perpustakaan',
      'subtitle': 'Bayar langsung dengan uang pas kepada petugas saat mengambil buku.',
      'icon': Icons.point_of_sale_rounded,
      'tag': 'Bayar di Tempat',
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedMethod = widget.appState.selectedPaymentMethod;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppHeader(
        title: 'Metode Pembayaran',
        subtitle: 'Langkah 3 dari 4 • Pilih Cara Pembayaran',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cost Notice Box
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total yang Harus Dibayar',
                        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Rp ${widget.totalCost}',
                        style: AppTypography.headlineSmall.copyWith(
                          color: AppColors.primaryNavy,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.accentLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Durasi ${widget.durationDays} Hari',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.accentSky,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Text(
              'Pilih Metode Pembayaran',
              style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Metode pembayaran resmi yang disetujui pengelola perpustakaan.',
              style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),

            // Methods list
            ...List.generate(_methods.length, (index) {
              final item = _methods[index];
              final method = item['method'] as PaymentMethod;
              final isSelected = _selectedMethod == method;

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.accentLight.withValues(alpha: 0.35) : AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? AppColors.accentSky : AppColors.border,
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: AppColors.softShadow,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      setState(() {
                        _selectedMethod = method;
                      });
                      widget.appState.setPaymentMethod(method);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                            color: isSelected ? AppColors.accentSky : AppColors.textMuted,
                            size: 24,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      item['icon'] as IconData,
                                      size: 18,
                                      color: AppColors.primaryNavy,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        item['title'] as String,
                                        style: AppTypography.titleMedium.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: isSelected ? AppColors.primary : AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  item['subtitle'] as String,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: isSelected ? AppColors.accentSky : AppColors.surfaceVariant,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    item['tag'] as String,
                                    style: AppTypography.labelSmall.copyWith(
                                      color: isSelected ? Colors.white : AppColors.textSecondary,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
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
            text: 'Lanjutkan ke Petunjuk Bayar',
            icon: Icons.arrow_forward_rounded,
            onPressed: () {
              // Create loan and payment records in state atomically!
              final newLoan = widget.appState.submitLoanRequest();
              final newPayment = widget.appState.currentCreatedPayment!;

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PaymentInstructionScreen(
                    loan: newLoan,
                    payment: newPayment,
                    appState: widget.appState,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
