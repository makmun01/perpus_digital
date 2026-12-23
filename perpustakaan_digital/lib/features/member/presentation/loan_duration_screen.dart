import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/models/book_model.dart';
import '../../../core/services/app_state_provider.dart';
import 'loan_summary_screen.dart';

class LoanDurationScreen extends StatefulWidget {
  final BookModel book;
  final AppStateProvider appState;

  const LoanDurationScreen({
    super.key,
    required this.book,
    required this.appState,
  });

  @override
  State<LoanDurationScreen> createState() => _LoanDurationScreenState();
}

class _LoanDurationScreenState extends State<LoanDurationScreen> {
  late int _selectedDays;

  final List<Map<String, dynamic>> _durations = [
    {
      'days': 3,
      'label': '3 Hari',
      'tag': 'Cepat',
      'desc': 'Cocok untuk membaca ringkas / artikel & bab esensial.',
    },
    {
      'days': 7,
      'label': '7 Hari (1 Minggu)',
      'tag': 'Paling Populer',
      'desc': 'Waktu standar membaca santai dan telaah menyeluruh.',
    },
    {
      'days': 14,
      'label': '14 Hari (2 Minggu)',
      'tag': 'Rekomendasi',
      'desc': 'Ideal untuk buku tebal dan referensi pengerjaan tugas.',
    },
    {
      'days': 30,
      'label': '30 Hari (1 Bulan)',
      'tag': 'Riset & Skripsi',
      'desc': 'Khusus kebutuhan penelitian mendalam dan tugas akhir.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedDays = widget.appState.selectedDurationDays;
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dueDate = now.add(Duration(days: _selectedDays));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppHeader(
        title: 'Durasi Peminjaman',
        subtitle: 'Langkah 1 dari 4 • Tentukan Waktu Pinjam',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Selected Book Mini Bar
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      widget.book.coverUrl,
                      width: 48,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 48,
                        height: 64,
                        color: AppColors.primaryContainer,
                        child: const Icon(Icons.book, color: Colors.white70),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.book.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Karya ${widget.book.author}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Biaya: Rp ${widget.book.loanFee}',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.primaryNavy,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Text(
              'Pilih Durasi yang Diizinkan',
              style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Durasi peminjaman ditentukan berdasarkan regulasi standar perpustakaan.',
              style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 14),

            // Duration Selection Options
            ...List.generate(_durations.length, (index) {
              final d = _durations[index];
              final days = d['days'] as int;
              final isSelected = _selectedDays == days;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.accentLight.withValues(alpha: 0.4) : AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected ? AppColors.accentSky : AppColors.border,
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: AppColors.softShadow,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      setState(() {
                        _selectedDays = days;
                      });
                      widget.appState.setLoanDuration(days);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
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
                                    Text(
                                      d['label'] as String,
                                      style: AppTypography.titleMedium.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: isSelected ? AppColors.primary : AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: isSelected ? AppColors.accentSky : AppColors.surfaceVariant,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        d['tag'] as String,
                                        style: AppTypography.labelSmall.copyWith(
                                          color: isSelected ? Colors.white : AppColors.textSecondary,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  d['desc'] as String,
                                  style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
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
            const SizedBox(height: 16),

            // Due Date Calculated Box
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.accentLightBlue.withValues(alpha: 0.5)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.accentLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.event_available_rounded,
                      color: AppColors.accentSky,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Perkiraan Tanggal Jatuh Tempo',
                          style: AppTypography.labelSmall.copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _formatDate(dueDate),
                          style: AppTypography.titleMedium.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryNavy,
                          ),
                        ),
                        Text(
                          'Batas pengembalian pukul 23:59 WIB',
                          style: AppTypography.bodySmall.copyWith(fontSize: 11),
                        ),
                      ],
                    ),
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
            text: 'Lanjutkan ke Ringkasan Biaya',
            icon: Icons.arrow_forward_rounded,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LoanSummaryScreen(
                    book: widget.book,
                    appState: widget.appState,
                    durationDays: _selectedDays,
                    dueDate: dueDate,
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
