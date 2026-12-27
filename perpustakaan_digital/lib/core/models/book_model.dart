class EbookChapter {
  final String title;
  final String content;

  const EbookChapter({
    required this.title,
    required this.content,
  });

  factory EbookChapter.fromJson(Map<String, dynamic> json) {
    return EbookChapter(
      title: json['title']?.toString() ?? 'Bab',
      content: json['content']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'content': content,
      };
}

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
  final bool isEbook;
  final List<EbookChapter> ebookChapters;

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
    this.isEbook = false,
    this.ebookChapters = const [],
  });

  bool get isAvailable => isActive && availableCopies > 0;

  factory BookModel.fromJson(Map<String, dynamic> json) {
    final chaptersRaw = json['ebookChapters'] as List<dynamic>? ?? const [];
    return BookModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      author: json['author']?.toString() ?? '',
      publisher: json['publisher']?.toString() ?? '',
      year: (json['year'] as num?)?.toInt() ?? 2024,
      isbn: json['isbn']?.toString() ?? '',
      category: json['category']?.toString() ?? 'Lainnya',
      description: json['description']?.toString() ?? '',
      coverUrl: json['coverUrl']?.toString() ?? '',
      totalCopies: (json['totalCopies'] as num?)?.toInt() ?? 1,
      availableCopies: (json['availableCopies'] as num?)?.toInt() ?? 0,
      isActive: json['isActive'] as bool? ?? true,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      pageCount: (json['pageCount'] as num?)?.toInt() ?? 300,
      loanFee: (json['loanFee'] as num?)?.toInt() ?? 5000,
      isEbook: json['isEbook'] as bool? ?? false,
      ebookChapters: chaptersRaw
          .map((e) => EbookChapter.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'author': author,
        'publisher': publisher,
        'year': year,
        'isbn': isbn,
        'category': category,
        'description': description,
        'coverUrl': coverUrl,
        'totalCopies': totalCopies,
        'availableCopies': availableCopies,
        'isActive': isActive,
        'rating': rating,
        'pageCount': pageCount,
        'loanFee': loanFee,
        'isEbook': isEbook,
        'ebookChapters': ebookChapters.map((e) => e.toJson()).toList(),
      };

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
    bool? isEbook,
    List<EbookChapter>? ebookChapters,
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
      isEbook: isEbook ?? this.isEbook,
      ebookChapters: ebookChapters ?? this.ebookChapters,
    );
  }
}
