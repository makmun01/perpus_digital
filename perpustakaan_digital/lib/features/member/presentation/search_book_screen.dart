import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/book_card.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/services/app_state_provider.dart';
import 'book_detail_screen.dart';

class SearchBookScreen extends StatefulWidget {
  final AppStateProvider appState;

  const SearchBookScreen({super.key, required this.appState});

  @override
  State<SearchBookScreen> createState() => _SearchBookScreenState();
}

class _SearchBookScreenState extends State<SearchBookScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<String> _popularKeywords = [
    'Clean Code',
    'Atomic Habits',
    'Sapiens',
    'Teknologi',
    'Psikologi',
    'Bisnis',
  ];

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.appState.searchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    widget.appState.setSearchQuery(query);
    setState(() {});
  }

  void _applyKeyword(String keyword) {
    _searchController.text = keyword;
    _onSearchChanged(keyword);
  }

  @override
  Widget build(BuildContext context) {
    final query = widget.appState.searchQuery;
    final results = widget.appState.filteredBooks;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () {
            widget.appState.setSearchQuery('');
            Navigator.pop(context);
          },
        ),
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Cari judul, penulis, penerbit...',
                hintStyle: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
                prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppColors.textSecondary),
                suffixIcon: query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.textSecondary),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Popular keywords chips
          if (query.isEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                'Pencarian Populer',
                style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _popularKeywords.map((kw) {
                  return ActionChip(
                    label: Text(kw),
                    avatar: const Icon(Icons.trending_up_rounded, size: 14, color: AppColors.accentSky),
                    backgroundColor: AppColors.surface,
                    labelStyle: AppTypography.labelSmall.copyWith(
                      color: AppColors.textPrimary,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: const BorderSide(color: AppColors.border),
                    ),
                    onPressed: () => _applyKeyword(kw),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
          ] else ...[
            // Result count banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: AppColors.surface,
              child: Text(
                'Menampilkan ${results.length} hasil untuk "$query"',
                style: AppTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
          ],

          // Search Results
          Expanded(
            child: query.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search_rounded, size: 64, color: AppColors.border),
                        const SizedBox(height: 12),
                        Text(
                          'Ketik kata kunci untuk mulai mencari',
                          style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  )
                : results.isEmpty
                    ? EmptyStateView(
                        title: 'Buku Tidak Ditemukan',
                        message: 'Tidak ada koleksi buku yang cocok dengan "$query". Coba kata kunci lain atau periksa ejaan.',
                        buttonText: 'Hapus Pencarian',
                        onButtonPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: results.length,
                        itemBuilder: (context, index) {
                          final book = results[index];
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
