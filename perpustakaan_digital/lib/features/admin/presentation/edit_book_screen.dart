import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/models/book_model.dart';
import '../../../core/services/app_state_provider.dart';
import '../../../core/services/mock_database_service.dart';

class EditBookScreen extends StatefulWidget {
  final BookModel book;
  final AppStateProvider appState;

  const EditBookScreen({
    super.key,
    required this.book,
    required this.appState,
  });

  @override
  State<EditBookScreen> createState() => _EditBookScreenState();
}

class _EditBookScreenState extends State<EditBookScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _authorController;
  late TextEditingController _publisherController;
  late TextEditingController _yearController;
  late TextEditingController _isbnController;
  late TextEditingController _totalCopiesController;
  late TextEditingController _availableCopiesController;
  late TextEditingController _feeController;
  late TextEditingController _coverUrlController;
  late TextEditingController _descriptionController;
  late String _selectedCategory;
  late bool _isActive;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final b = widget.book;
    _titleController = TextEditingController(text: b.title);
    _authorController = TextEditingController(text: b.author);
    _publisherController = TextEditingController(text: b.publisher);
    _yearController = TextEditingController(text: '${b.year}');
    _isbnController = TextEditingController(text: b.isbn);
    _totalCopiesController = TextEditingController(text: '${b.totalCopies}');
    _availableCopiesController = TextEditingController(text: '${b.availableCopies}');
    _feeController = TextEditingController(text: '${b.loanFee}');
    _coverUrlController = TextEditingController(text: b.coverUrl);
    _descriptionController = TextEditingController(text: b.description);
    _selectedCategory = b.category;
    _isActive = b.isActive;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _publisherController.dispose();
    _yearController.dispose();
    _isbnController.dispose();
    _totalCopiesController.dispose();
    _availableCopiesController.dispose();
    _feeController.dispose();
    _coverUrlController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _handleUpdateBook() {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          final total = int.tryParse(_totalCopiesController.text) ?? widget.book.totalCopies;
          final available = int.tryParse(_availableCopiesController.text) ?? widget.book.availableCopies;

          final updated = widget.book.copyWith(
            title: _titleController.text.trim(),
            author: _authorController.text.trim(),
            publisher: _publisherController.text.trim(),
            year: int.tryParse(_yearController.text) ?? widget.book.year,
            isbn: _isbnController.text.trim(),
            category: _selectedCategory,
            totalCopies: total,
            availableCopies: available > total ? total : available,
            loanFee: int.tryParse(_feeController.text) ?? widget.book.loanFee,
            coverUrl: _coverUrlController.text.trim(),
            description: _descriptionController.text.trim(),
            isActive: _isActive,
          );

          widget.appState.editBook(updated);
          setState(() => _isLoading = false);

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Perubahan data buku berhasil disimpan!'),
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
      appBar: AppHeader(
        title: 'Edit Buku',
        subtitle: 'ID: ${widget.book.id}',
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
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Perbarui Informasi Buku',
                          style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Judul Lengkap Buku',
                          controller: _titleController,
                          validator: (val) => val == null || val.trim().isEmpty ? 'Wajib diisi' : null,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: CustomTextField(
                                label: 'Pengarang / Penulis',
                                controller: _authorController,
                                validator: (val) => val == null || val.trim().isEmpty ? 'Wajib diisi' : null,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: CustomTextField(
                                label: 'Nomor ISBN',
                                controller: _isbnController,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: CustomTextField(
                                label: 'Penerbit',
                                controller: _publisherController,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: CustomTextField(
                                label: 'Tahun Terbit',
                                controller: _yearController,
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
                                label: 'Total Eksemplar',
                                controller: _totalCopiesController,
                                keyboardType: TextInputType.number,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: CustomTextField(
                                label: 'Tersedia di Rak',
                                controller: _availableCopiesController,
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Biaya Sewa / Layanan (Rp)',
                          controller: _feeController,
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'URL Sampul',
                          controller: _coverUrlController,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Deskripsi / Sinopsis',
                          controller: _descriptionController,
                          maxLines: 4,
                        ),
                        const SizedBox(height: 16),
                        // Active status toggle switch
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Status Publikasi Aktif'),
                          subtitle: const Text('Nonaktifkan jika buku sementara ditarik dari peminjaman'),
                          value: _isActive,
                          activeTrackColor: AppColors.primary,
                          onChanged: (val) => setState(() => _isActive = val),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  CustomButton(
                    text: 'Simpan Perubahan Data Buku',
                    icon: Icons.save_rounded,
                    isLoading: _isLoading,
                    onPressed: _handleUpdateBook,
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
