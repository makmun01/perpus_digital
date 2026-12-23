import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/book_card.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/services/app_state_provider.dart';
import '../../../core/services/mock_database_service.dart';
import 'book_detail_screen.dart';
import 'search_book_screen.dart';

class BookCatalogScreen extends StatefulWidget {
  final AppStateProvider appState;

  const BookCatalogScreen({super.key, required this.appState});

  @override
  State<BookCatalogScreen> createState() => _BookCatalogScreenState();
}

class _BookCatalogScreenState extends State<BookCatalogScreen> {
  bool _isGridView = true;

  @override
  Widget build(BuildContext context) {
    final books = widget.appState.filteredBooks;
    final categories = MockDatabaseService.categories;
    final selectedCategory = widget.appState.selectedCategory;
    final onlyAvailable = widget.appState.onlyAvailableFilter;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppHeader(
        title: 'Katalog Perpustakaan',
        subtitle: '${books.length} judul koleksi ditemukan',
        showBack: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded, color: AppColors.textPrimary),
            tooltip: 'Cari Buku',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SearchBookScreen(appState: widget.appState),
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(
              _isGridView ? Icons.view_list_rounded : Icons.grid_view_rounded,
              color: AppColors.textPrimary,
            ),
            tooltip: _isGridView ? 'Tampilan Daftar' : 'Tampilan Grid',
            onPressed: () {
              setState(() {
                _isGridView = !_isGridView;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Section
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category Chips Horizontal
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      final isSelected = selectedCategory == category;

                      return FilterChip(
                        selected: isSelected,
                        label: Text(category),
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                        ),
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.surfaceVariant,
                        showCheckmark: false,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isSelected ? AppColors.primary : AppColors.border,
                          ),
                        ),
                        onSelected: (selected) {
                          widget.appState.setSelectedCategory(category);
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                // Toggle "Hanya Tersedia" Filter
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.filter_list_rounded,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Filter Status:',
                            style: AppTypography.bodySmall.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      InkWell(
                        onTap: () {
                          widget.appState.toggleOnlyAvailable(!onlyAvailable);
                        },
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: onlyAvailable ? AppColors.successLight : AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: onlyAvailable ? AppColors.success : AppColors.border,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                onlyAvailable ? Icons.check_circle : Icons.radio_button_unchecked,
                                size: 14,
                                color: onlyAvailable ? AppColors.successDark : AppColors.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Hanya Buku Tersedia',
                                style: AppTypography.labelSmall.copyWith(
                                  color: onlyAvailable ? AppColors.successDark : AppColors.textSecondary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),

          // Catalog Content
          Expanded(
            child: books.isEmpty
                ? EmptyStateView(
                    title: 'Tidak Ada Buku Ditemukan',
                    message: 'Tidak ada koleksi yang sesuai dengan kategori atau filter ketersediaan yang dipilih.',
                    buttonText: 'Reset Filter',
                    onButtonPressed: () {
                      widget.appState.resetFilters();
                    },
                  )
                : _isGridView
                    ? GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: 0.62,
                        ),
                        itemCount: books.length,
                        itemBuilder: (context, index) {
                          final book = books[index];
                          return BookCardGrid(
                            book: book,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BookDetailScreen(
                                    book: book,
                                    appState: widget.appState,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: books.length,
                        itemBuilder: (context, index) {
                          final book = books[index];
                          return BookCardList(
                            book: book,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BookDetailScreen(
                                    book: book,
                                    appState: widget.appState,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
