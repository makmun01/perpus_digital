import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/services/app_state_provider.dart';

class BookAvailabilityScreen extends StatefulWidget {
  final AppStateProvider appState;

  const BookAvailabilityScreen({super.key, required this.appState});

  @override
  State<BookAvailabilityScreen> createState() => _BookAvailabilityScreenState();
}

class _BookAvailabilityScreenState extends State<BookAvailabilityScreen> {
  String _filter = 'all'; // all, in_stock, out_of_stock

  @override
  Widget build(BuildContext context) {
    final allBooks = widget.appState.allBooks;
    final books = allBooks.where((b) {
      if (_filter == 'in_stock') return b.availableCopies > 0;
      if (_filter == 'out_of_stock') return b.availableCopies == 0;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'Manajemen Ketersediaan & Stok Eksemplar',
              style: AppTypography.displayMedium.copyWith(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Atur ketersediaan buku secara langsung, tambah atau kurangi eksemplar fisik di rak.',
              style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),

            // Filter chips
            Row(
              children: [
                _buildFilterChip('all', 'Semua Koleksi (${allBooks.length})'),
                const SizedBox(width: 8),
                _buildFilterChip('in_stock', 'Tersedia di Rak (${allBooks.where((b) => b.availableCopies > 0).length})'),
                const SizedBox(width: 8),
                _buildFilterChip('out_of_stock', 'Stok Habis (${allBooks.where((b) => b.availableCopies == 0).length})'),
              ],
            ),
            const SizedBox(height: 20),

            // Stock Table Cards
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
                boxShadow: AppColors.softShadow,
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: books.length,
                separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.border),
                itemBuilder: (context, index) {
                  final book = books[index];

                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Cover
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            book.coverUrl,
                            width: 50,
                            height: 68,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 50,
                              height: 68,
                              color: AppColors.primaryContainer,
                              child: const Icon(Icons.book, color: Colors.white70),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Book Info
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                book.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Penulis: ${book.author} • ISBN: ${book.isbn}',
                                style: AppTypography.bodySmall,
                              ),
                              const SizedBox(height: 4),
                              StatusBadge.bookAvailability(book),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Quick Adjust Available Copies
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'Eksemplar Siap Pinjam',
                              style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove, size: 16),
                                    splashRadius: 18,
                                    onPressed: book.availableCopies > 0
                                        ? () {
                                            widget.appState.updateBookCopies(
                                              book.id,
                                              totalCopies: book.totalCopies,
                                              availableCopies: max(0, book.availableCopies - 1),
                                            );
                                          }
                                        : null,
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    child: Text(
                                      '${book.availableCopies} / ${book.totalCopies}',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add, size: 16),
                                    splashRadius: 18,
                                    onPressed: book.availableCopies < book.totalCopies
                                        ? () {
                                            widget.appState.updateBookCopies(
                                              book.id,
                                              totalCopies: book.totalCopies,
                                              availableCopies: min(book.totalCopies, book.availableCopies + 1),
                                            );
                                          }
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 20),
                        // Status Toggle Button
                        Column(
                          children: [
                            Text(
                              'Status Buku',
                              style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted),
                            ),
                            const SizedBox(height: 4),
                            Switch(
                              value: book.isActive,
                              activeTrackColor: AppColors.primary,
                              onChanged: (val) {
                                widget.appState.toggleBookAvailability(book.id);
                              },
                            ),
                          ],
                        ),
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
    final isSelected = _filter == key;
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
      onSelected: (_) => setState(() => _filter = key),
    );
  }
}
