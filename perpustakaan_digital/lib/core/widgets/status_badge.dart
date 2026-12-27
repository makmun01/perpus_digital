import 'package:flutter/material.dart';
import '../models/book_model.dart';
import '../models/loan_model.dart';
import '../models/payment_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.icon,
  });

  factory StatusBadge.bookAvailability(BookModel book) {
    if (!book.isActive) {
      return const StatusBadge(
        label: 'Diarsipkan',
        backgroundColor: AppColors.surfaceHighlight,
        textColor: AppColors.textSecondary,
        icon: Icons.archive_outlined,
      );
    }
    if (book.availableCopies > 0) {
      return StatusBadge(
        label: 'Tersedia (${book.availableCopies} eks)',
        backgroundColor: AppColors.successLight,
        textColor: AppColors.successDark,
        icon: Icons.check_circle_outline,
      );
    } else {
      return const StatusBadge(
        label: 'Stok Habis',
        backgroundColor: AppColors.dangerLight,
        textColor: AppColors.dangerDark,
        icon: Icons.highlight_off,
      );
    }
  }

  factory StatusBadge.loanStatus(LoanStatus status) {
    switch (status) {
      case LoanStatus.requested:
        return const StatusBadge(
          label: 'Menunggu Persetujuan',
          backgroundColor: AppColors.warningLight,
          textColor: AppColors.warningDark,
          icon: Icons.hourglass_top_rounded,
        );
      case LoanStatus.approved:
        return const StatusBadge(
          label: 'Disetujui',
          backgroundColor: AppColors.infoLight,
          textColor: AppColors.infoDark,
          icon: Icons.thumb_up_alt_outlined,
        );
      case LoanStatus.ready_for_pickup:
        return const StatusBadge(
          label: 'Siap Diambil',
          backgroundColor: AppColors.accentLight,
          textColor: AppColors.accentSky,
          icon: Icons.qr_code_rounded,
        );
      case LoanStatus.borrowed:
        return const StatusBadge(
          label: 'Sedang Dipinjam',
          backgroundColor: AppColors.infoLight,
          textColor: AppColors.infoDark,
          icon: Icons.auto_stories_outlined,
        );
      case LoanStatus.returned:
        return const StatusBadge(
          label: 'Selesai Dikembalikan',
          backgroundColor: AppColors.successLight,
          textColor: AppColors.successDark,
          icon: Icons.done_all_rounded,
        );
      case LoanStatus.rejected:
        return const StatusBadge(
          label: 'Ditolak',
          backgroundColor: AppColors.dangerLight,
          textColor: AppColors.dangerDark,
          icon: Icons.cancel_outlined,
        );
      case LoanStatus.overdue:
        return const StatusBadge(
          label: 'Terlambat',
          backgroundColor: AppColors.dangerLight,
          textColor: AppColors.dangerDark,
          icon: Icons.warning_amber_rounded,
        );
      case LoanStatus.cancelled:
        return const StatusBadge(
          label: 'Dibatalkan',
          backgroundColor: AppColors.surfaceHighlight,
          textColor: AppColors.textSecondary,
          icon: Icons.close,
        );
    }
  }

  factory StatusBadge.paymentStatus(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.unpaid:
        return const StatusBadge(
          label: 'Belum Dibayar',
          backgroundColor: AppColors.warningLight,
          textColor: AppColors.warningDark,
          icon: Icons.payment_outlined,
        );
      case PaymentStatus.pending_verification:
        return const StatusBadge(
          label: 'Menunggu Verifikasi',
          backgroundColor: AppColors.accentLight,
          textColor: AppColors.accentSky,
          icon: Icons.pending_actions_rounded,
        );
      case PaymentStatus.paid:
        return const StatusBadge(
          label: 'Lunas & Sah',
          backgroundColor: AppColors.successLight,
          textColor: AppColors.successDark,
          icon: Icons.verified_rounded,
        );
      case PaymentStatus.rejected:
        return const StatusBadge(
          label: 'Verifikasi Ditolak',
          backgroundColor: AppColors.dangerLight,
          textColor: AppColors.dangerDark,
          icon: Icons.error_outline_rounded,
        );
      case PaymentStatus.refunded:
        return const StatusBadge(
          label: 'Dikembalikan',
          backgroundColor: AppColors.surfaceHighlight,
          textColor: AppColors.textSecondary,
          icon: Icons.replay,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: textColor),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelSmall.copyWith(
                color: textColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
