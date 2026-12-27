import 'package:flutter/material.dart';
import '../../../core/models/book_model.dart';
import '../../../core/services/app_state_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class EbookReaderScreen extends StatefulWidget {
  final BookModel book;
  final AppStateProvider appState;

  const EbookReaderScreen({
    super.key,
    required this.book,
    required this.appState,
  });

  @override
  State<EbookReaderScreen> createState() => _EbookReaderScreenState();
}

class _EbookReaderScreenState extends State<EbookReaderScreen> {
  int _chapterIndex = 0;

  List<EbookChapter> get _chapters {
    if (widget.book.ebookChapters.isNotEmpty) {
      return widget.book.ebookChapters;
    }
    return [
      EbookChapter(
        title: 'Bab 1: Ringkasan Digital',
        content: widget.book.description.isNotEmpty
            ? widget.book.description
            : 'Konten E-Book sedang disiapkan oleh perpustakaan.',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final mode = widget.appState.ebookThemeMode;
        final fontSize = widget.appState.ebookFontSize;

        final bgColor = switch (mode) {
          'sepia' => const Color(0xFFF6EFE0),
          'dark' => const Color(0xFF121826),
          _ => Colors.white,
        };
        final textColor = switch (mode) {
          'sepia' => const Color(0xFF3E3021),
          'dark' => const Color(0xFFE5E7EB),
          _ => AppColors.textPrimary,
        };
        final mutedColor = switch (mode) {
          'sepia' => const Color(0xFF6B5A45),
          'dark' => const Color(0xFF9CA3AF),
          _ => AppColors.textSecondary,
        };

        final chapters = _chapters;
        final currentChapter = chapters[_chapterIndex];
        final progress = (_chapterIndex + 1) / chapters.length;

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            backgroundColor: bgColor,
            foregroundColor: textColor,
            elevation: 0,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.book.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleMedium.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'E-Book • Bab ${_chapterIndex + 1} dari ${chapters.length}',
                  style: AppTypography.labelSmall.copyWith(color: mutedColor),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.text_fields_rounded),
                tooltip: 'Pengaturan Baca',
                onPressed: () => _showReaderSettings(context),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(3),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: mutedColor.withValues(alpha: 0.2),
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                minHeight: 3,
              ),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currentChapter.title,
                      style: AppTypography.headlineSmall.copyWith(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Oleh ${widget.book.author}',
                      style: AppTypography.bodySmall.copyWith(color: mutedColor),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      currentChapter.content,
                      style: TextStyle(
                        fontSize: fontSize,
                        height: 1.75,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: bgColor,
              border: Border(top: BorderSide(color: mutedColor.withValues(alpha: 0.2))),
            ),
            child: SafeArea(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: _chapterIndex > 0
                        ? () => setState(() => _chapterIndex--)
                        : null,
                    icon: const Icon(Icons.chevron_left_rounded),
                    label: const Text('Sebelumnya'),
                  ),
                  Text(
                    '${_chapterIndex + 1} / ${chapters.length}',
                    style: AppTypography.labelMedium.copyWith(color: mutedColor),
                  ),
                  TextButton.icon(
                    onPressed: _chapterIndex < chapters.length - 1
                        ? () => setState(() => _chapterIndex++)
                        : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                    label: const Text('Berikutnya'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showReaderSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return ListenableBuilder(
          listenable: widget.appState,
          builder: (_, __) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tampilan Pembaca E-Book',
                    style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Text('Ukuran Huruf: ${widget.appState.ebookFontSize.toInt()} pt'),
                  Slider(
                    value: widget.appState.ebookFontSize,
                    min: 12,
                    max: 24,
                    divisions: 6,
                    onChanged: (val) => widget.appState.setEbookFontSize(val),
                  ),
                  const SizedBox(height: 12),
                  Text('Tema Latar', style: AppTypography.titleMedium),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _themeChip('light', 'Terang', Colors.white, AppColors.textPrimary),
                      const SizedBox(width: 10),
                      _themeChip('sepia', 'Sepia', const Color(0xFFF6EFE0), const Color(0xFF3E3021)),
                      const SizedBox(width: 10),
                      _themeChip('dark', 'Gelap', const Color(0xFF121826), Colors.white),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _themeChip(String mode, String label, Color bg, Color fg) {
    final selected = widget.appState.ebookThemeMode == mode;
    return Expanded(
      child: InkWell(
        onTap: () => widget.appState.setEbookThemeMode(mode),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 2 : 1,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(color: fg, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }
}
