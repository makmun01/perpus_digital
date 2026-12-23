class BookModel {
  final String id;
  final String title;
  final String author;
  final String publisher;
  final int year;
  final String isbn;
  final String category;
  final String description;
  final String coverUrl;
  final int totalCopies;
  final int availableCopies;
  final bool isActive;
  final double rating;
  final int pageCount;
  final int loanFee; // Biaya pemeliharaan/layanan per peminjaman (Rp)

  const BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.publisher,
    required this.year,
    required this.isbn,
    required this.category,
    required this.description,
    required this.coverUrl,
    required this.totalCopies,
    required this.availableCopies,
    this.isActive = true,
    this.rating = 4.8,
    this.pageCount = 320,
    this.loanFee = 5000,
  });

  bool get isAvailable => isActive && availableCopies > 0;

  BookModel copyWith({
    String? id,
    String? title,
    String? author,
    String? publisher,
    int? year,
    String? isbn,
    String? category,
    String? description,
    String? coverUrl,
    int? totalCopies,
    int? availableCopies,
    bool? isActive,
    double? rating,
    int? pageCount,
    int? loanFee,
  }) {
    return BookModel(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      publisher: publisher ?? this.publisher,
      year: year ?? this.year,
      isbn: isbn ?? this.isbn,
      category: category ?? this.category,
      description: description ?? this.description,
      coverUrl: coverUrl ?? this.coverUrl,
      totalCopies: totalCopies ?? this.totalCopies,
      availableCopies: availableCopies ?? this.availableCopies,
      isActive: isActive ?? this.isActive,
      rating: rating ?? this.rating,
      pageCount: pageCount ?? this.pageCount,
      loanFee: loanFee ?? this.loanFee,
    );
  }
}
