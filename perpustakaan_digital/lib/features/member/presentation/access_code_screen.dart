import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/models/loan_model.dart';
import '../../../core/models/access_code_model.dart';
import '../../../core/services/app_state_provider.dart';
import 'member_main_layout.dart';

class AccessCodeScreen extends StatelessWidget {
  final AccessCodeModel accessCode;
  final LoanModel loan;
  final AppStateProvider appState;

  const AccessCodeScreen({
    super.key,
    required this.accessCode,
    required this.loan,
    required this.appState,
  });

  String _formatDateTime(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}, $hour:$minute WIB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppHeader(
        title: 'Tiket Kode Akses',
        subtitle: 'ID Pinjaman: ${loan.loanId}',
        onBack: () {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) => MemberMainLayout(appState: appState, initialIndex: 2),
            ),
            (route) => false,
          );
        },
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        child: Column(
          children: [
            // Ticket Container
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border),
                boxShadow: AppColors.elevatedShadow,
              ),
              child: Column(
                children: [
                  // Ticket Top Header
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: const BoxDecoration(
                      color: AppColors.primaryNavy,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(23)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.verified_rounded, color: AppColors.accentLightBlue, size: 22),
                            const SizedBox(width: 8),
                            Text(
                              'TIKET PENGAMBILAN RESMI',
                              style: AppTypography.labelMedium.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.success,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'LUNAS',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // QR Code & String Code Body
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        // Real Scannable QR Code for Access Ticket
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border, width: 1.5),
                          ),
                          child: QrImageView(
                            data: 'PERPUSTAKAAN|${accessCode.code}|${loan.loanId}',
                            version: QrVersions.auto,
                            size: 180,
                            eyeStyle: const QrEyeStyle(
                              eyeShape: QrEyeShape.square,
                              color: AppColors.primaryNavy,
                            ),
                            dataModuleStyle: const QrDataModuleStyle(
                              dataModuleShape: QrDataModuleShape.square,
                              color: AppColors.primaryNavy,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'KODE AKSES UNIK',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.textMuted,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        // Big Code Display with Copy Button
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              accessCode.code,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryNavy,
                                letterSpacing: 3,
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.copy_rounded, color: AppColors.accentSky, size: 20),
                              tooltip: 'Salin Kode Akses',
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Kode ${accessCode.code} disalin ke papan klip')),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        StatusBadge.loanStatus(loan.status),
                      ],
                    ),
                  ),

                  // Perforated line effect with notches
                  Row(
                    children: [
                      Container(
                        width: 14,
                        height: 28,
                        decoration: const BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.horizontal(right: Radius.circular(14)),
                        ),
                      ),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return Flex(
                              direction: Axis.horizontal,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: List.generate(
                                (constraints.constrainWidth() / 12).floor(),
                                (_) => const SizedBox(
                                  width: 6,
                                  height: 1.5,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(color: AppColors.border),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      Container(
                        width: 14,
                        height: 28,
                        decoration: const BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.horizontal(left: Radius.circular(14)),
                        ),
                      ),
                    ],
                  ),

                  // Ticket Info Footer
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        _buildTicketInfoRow('Judul Buku', loan.bookTitle),
                        const SizedBox(height: 10),
                        _buildTicketInfoRow('Nama Peminjam', loan.userName),
                        const SizedBox(height: 10),
                        _buildTicketInfoRow('Durasi Pinjam', '${loan.durationDays} Hari'),
                        const SizedBox(height: 10),
                        _buildTicketInfoRow(
                          'Berlaku Hingga',
                          _formatDateTime(accessCode.expiresAt),
                          valueColor: AppColors.danger,
                        ),
                        const SizedBox(height: 10),
                        _buildTicketInfoRow('Lokasi Pengambilan', 'Meja Layanan Lantai 1'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // How to Use Instructions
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
                  Row(
                    children: [
                      const Icon(Icons.help_outline_rounded, color: AppColors.accentSky, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Petunjuk Pengambilan Buku',
                        style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildInstructionStep(
                    '1',
                    'Kunjungi Perpustakaan',
                    'Datang langsung ke Gedung Perpustakaan sebelum masa berlaku tiket berakhir.',
                  ),
                  const SizedBox(height: 10),
                  _buildInstructionStep(
                    '2',
                    'Tunjukkan Kode Tiket',
                    'Tunjukkan kode QR atau teks tiket ini kepada petugas di meja pelayanan.',
                  ),
                  const SizedBox(height: 10),
                  _buildInstructionStep(
                    '3',
                    'Validasi & Ambil Buku',
                    'Petugas akan memvalidasi kode di sistem dan menyerahkan buku fisik kepada Anda.',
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
            text: 'Selesai & Ke Daftar Pinjaman',
            icon: Icons.check_rounded,
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => MemberMainLayout(appState: appState, initialIndex: 2),
                ),
                (route) => false,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTicketInfoRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: AppTypography.labelLarge.copyWith(
              color: valueColor ?? AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInstructionStep(String stepNumber, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: const BoxDecoration(
            color: AppColors.accentLight,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              stepNumber,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.accentSky,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.titleMedium.copyWith(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
