enum LoanStatus {
  requested,
  approved,
  ready_for_pickup,
  borrowed,
  returned,
  rejected,
  cancelled,
  overdue,
}

class LoanModel {
  final String loanId;
  final String userId;
  final String userName;
  final String bookId;
  final String bookTitle;
  final String bookAuthor;
  final String bookCoverUrl;
  final int durationDays;
  final DateTime requestedAt;
  final DateTime? approvedAt;
  final DateTime? borrowedAt;
  final DateTime? dueAt;
  final DateTime? returnedAt;
  final LoanStatus status;
  final String? approvedBy;
  final String? rejectionReason;
  final String? accessCodeId;
  final String? paymentId;

  const LoanModel({
    required this.loanId,
    required this.userId,
    required this.userName,
    required this.bookId,
    required this.bookTitle,
    required this.bookAuthor,
    required this.bookCoverUrl,
    required this.durationDays,
    required this.requestedAt,
    this.approvedAt,
    this.borrowedAt,
    this.dueAt,
    this.returnedAt,
    required this.status,
    this.approvedBy,
    this.rejectionReason,
    this.accessCodeId,
    this.paymentId,
  });

  factory LoanModel.fromJson(Map<String, dynamic> json) {
    final statusStr = json['status']?.toString() ?? 'requested';
    final parsedStatus = LoanStatus.values.firstWhere(
      (s) => s.name == statusStr,
      orElse: () => LoanStatus.requested,
    );
    return LoanModel(
      loanId: json['loanId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      userName: json['userName']?.toString() ?? '',
      bookId: json['bookId']?.toString() ?? '',
      bookTitle: json['bookTitle']?.toString() ?? '',
      bookAuthor: json['bookAuthor']?.toString() ?? '',
      bookCoverUrl: json['bookCoverUrl']?.toString() ?? '',
      durationDays: (json['durationDays'] as num?)?.toInt() ?? 7,
      requestedAt: DateTime.tryParse(json['requestedAt']?.toString() ?? '') ?? DateTime.now(),
      approvedAt: json['approvedAt'] != null ? DateTime.tryParse(json['approvedAt'].toString()) : null,
      borrowedAt: json['borrowedAt'] != null ? DateTime.tryParse(json['borrowedAt'].toString()) : null,
      dueAt: json['dueAt'] != null ? DateTime.tryParse(json['dueAt'].toString()) : null,
      returnedAt: json['returnedAt'] != null ? DateTime.tryParse(json['returnedAt'].toString()) : null,
      status: parsedStatus,
      approvedBy: json['approvedBy']?.toString(),
      rejectionReason: json['rejectionReason']?.toString(),
      accessCodeId: json['accessCodeId']?.toString(),
      paymentId: json['paymentId']?.toString(),
    );
  }

  String get statusDisplayName {
    switch (status) {
      case LoanStatus.requested:
        return 'Menunggu Persetujuan';
      case LoanStatus.approved:
        return 'Disetujui Petugas';
      case LoanStatus.ready_for_pickup:
        return 'Siap Diambil';
      case LoanStatus.borrowed:
        return 'Sedang Dipinjam';
      case LoanStatus.returned:
        return 'Telah Dikembalikan';
      case LoanStatus.rejected:
        return 'Permintaan Ditolak';
      case LoanStatus.cancelled:
        return 'Dibatalkan';
      case LoanStatus.overdue:
        return 'Terlambat';
    }
  }

  LoanModel copyWith({
    String? loanId,
    String? userId,
    String? userName,
    String? bookId,
    String? bookTitle,
    String? bookAuthor,
    String? bookCoverUrl,
    int? durationDays,
    DateTime? requestedAt,
    DateTime? approvedAt,
    DateTime? borrowedAt,
    DateTime? dueAt,
    DateTime? returnedAt,
    LoanStatus? status,
    String? approvedBy,
    String? rejectionReason,
    String? accessCodeId,
    String? paymentId,
  }) {
    return LoanModel(
      loanId: loanId ?? this.loanId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      bookId: bookId ?? this.bookId,
      bookTitle: bookTitle ?? this.bookTitle,
      bookAuthor: bookAuthor ?? this.bookAuthor,
      bookCoverUrl: bookCoverUrl ?? this.bookCoverUrl,
      durationDays: durationDays ?? this.durationDays,
      requestedAt: requestedAt ?? this.requestedAt,
      approvedAt: approvedAt ?? this.approvedAt,
      borrowedAt: borrowedAt ?? this.borrowedAt,
      dueAt: dueAt ?? this.dueAt,
      returnedAt: returnedAt ?? this.returnedAt,
      status: status ?? this.status,
      approvedBy: approvedBy ?? this.approvedBy,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      accessCodeId: accessCodeId ?? this.accessCodeId,
      paymentId: paymentId ?? this.paymentId,
    );
  }
}
