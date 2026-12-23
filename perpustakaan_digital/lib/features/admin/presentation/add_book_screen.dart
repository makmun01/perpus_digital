import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/models/book_model.dart';
import '../../../core/services/app_state_provider.dart';
import '../../../core/services/mock_database_service.dart';

class AddBookScreen extends StatefulWidget {
  final AppStateProvider appState;

  const AddBookScreen({super.key, required this.appState});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _publisherController = TextEditingController();
  final _yearController = TextEditingController(text: '2026');
  final _isbnController = TextEditingController();
  final _copiesController = TextEditingController(text: '5');
  final _feeController = TextEditingController(text: '5000');
  final _coverUrlController = TextEditingController(
    text: 'https://images.unsplash.com/photo-1544947950-fa07a98d237f?auto=format&fit=crop&w=600&q=80',
  );
  final _descriptionController = TextEditingController();
  String _selectedCategory = 'Teknologi & Komputer';
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _publisherController.dispose();
    _yearController.dispose();
    _isbnController.dispose();
    _copiesController.dispose();
    _feeController.dispose();
    _coverUrlController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _handleSaveBook() {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) {
          final totalCopies = int.tryParse(_copiesController.text) ?? 5;
          final newBook = BookModel(
            id: 'book-${100 + Random().nextInt(900)}',
            title: _titleController.text.trim(),
            author: _authorController.text.trim(),
            publisher: _publisherController.text.trim(),
            year: int.tryParse(_yearController.text) ?? 2026,
            isbn: _isbnController.text.trim().isNotEmpty
                ? _isbnController.text.trim()
                : '978-${1000000000 + Random().nextInt(900000000)}',
            category: _selectedCategory,
            description: _descriptionController.text.trim().isNotEmpty
                ? _descriptionController.text.trim()
                : 'Buku referensi perpustakaan.',
            coverUrl: _coverUrlController.text.trim(),
            totalCopies: totalCopies,
            availableCopies: totalCopies,
            loanFee: int.tryParse(_feeController.text) ?? 5000,
          );

          widget.appState.addBook(newBook);
          setState(() => _isLoading = false);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Buku "${newBook.title}" berhasil ditambahkan ke katalog!'),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = MockDatabaseService.categories.skip(1).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppHeader(
        title: 'Tambah Buku Baru',
        subtitle: 'Input Metadata & Eksemplar Fisik',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                      boxShadow: AppColors.softShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Informasi Pokok Buku',
                          style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Judul Lengkap Buku',
                          hintText: 'Contoh: Refactoring: Improving the Design of Existing Code',
                          controller: _titleController,
                          prefixIcon: Icons.menu_book_rounded,
                          validator: (val) => val == null || val.trim().isEmpty ? 'Judul wajib diisi' : null,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: CustomTextField(
                                label: 'Nama Pengarang / Penulis',
                                hintText: 'Martin Fowler',
                                controller: _authorController,
                                prefixIcon: Icons.person_outline,
                                validator: (val) => val == null || val.trim().isEmpty ? 'Penulis wajib diisi' : null,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: CustomTextField(
                                label: 'Nomor ISBN',
                                hintText: '978-0201485677',
                                controller: _isbnController,
                                prefixIcon: Icons.qr_code_rounded,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: CustomTextField(
                                label: 'Nama Penerbit',
                                hintText: 'Addison-Wesley Professional',
                                controller: _publisherController,
                                prefixIcon: Icons.business_outlined,
                                validator: (val) => val == null || val.trim().isEmpty ? 'Penerbit wajib diisi' : null,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: CustomTextField(
                                label: 'Tahun Terbit',
                                hintText: '2024',
                                controller: _yearController,
                                prefixIcon: Icons.calendar_today_outlined,
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Category Dropdown
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kategori Koleksi',
                              style: AppTypography.labelMedium.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  isExpanded: true,
                                  value: _selectedCategory,
                                  items: categories
                                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                                      .toList(),
                                  onChanged: (val) {
                                    if (val != null) setState(() => _selectedCategory = val);
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: CustomTextField(
                                label: 'Jumlah Eksemplar Fisik',
                                hintText: '5',
                                controller: _copiesController,
                                prefixIcon: Icons.inventory_2_outlined,
                                keyboardType: TextInputType.number,
                                validator: (val) => val == null || val.isEmpty ? 'Jumlah wajib diisi' : null,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: CustomTextField(
                                label: 'Biaya Layanan Pinjam (Rp)',
                                hintText: '5000',
                                controller: _feeController,
                                prefixIcon: Icons.payments_outlined,
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'URL Gambar Sampul Buku',
                          hintText: 'https://...',
                          controller: _coverUrlController,
                          prefixIcon: Icons.image_outlined,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Deskripsi / Sinopsis Buku',
                          hintText: 'Tulis ringkasan isi buku...',
                          controller: _descriptionController,
                          maxLines: 4,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  CustomButton(
                    text: 'Simpan Koleksi Buku ke Katalog',
                    icon: Icons.check_circle_outline_rounded,
                    isLoading: _isLoading,
                    onPressed: _handleSaveBook,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
