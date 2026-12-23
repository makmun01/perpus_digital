enum PaymentStatus {
  unpaid,
  pending_verification,
  paid,
  rejected,
  refunded,
}

enum PaymentMethod {
  qris,
  bank_transfer,
  cash,
}

class PaymentModel {
  final String paymentId;
  final String loanId;
  final String userId;
  final String userName;
  final int amount;
  final int adminFee;
  final PaymentMethod method;
  final PaymentStatus status;
  final String? proofUrl;
  final String? proofNote;
  final String? verifiedBy;
  final DateTime? verifiedAt;
  final DateTime createdAt;
  final String? referenceCode;

  const PaymentModel({
    required this.paymentId,
    required this.loanId,
    required this.userId,
    required this.userName,
    required this.amount,
    this.adminFee = 1000,
    required this.method,
    required this.status,
    this.proofUrl,
    this.proofNote,
    this.verifiedBy,
    this.verifiedAt,
    required this.createdAt,
    this.referenceCode,
  });

  int get totalAmount => amount + adminFee;

  String get methodDisplayName {
    switch (method) {
      case PaymentMethod.qris:
        return 'QRIS (Semua E-Wallet/Bank)';
      case PaymentMethod.bank_transfer:
        return 'Transfer Bank (BCA / Mandiri / BNI)';
      case PaymentMethod.cash:
        return 'Tunai di Meja Layanan Perpustakaan';
    }
  }

  String get statusDisplayName {
    switch (status) {
      case PaymentStatus.unpaid:
        return 'Belum Dibayar';
      case PaymentStatus.pending_verification:
        return 'Menunggu Verifikasi Petugas';
      case PaymentStatus.paid:
        return 'Lunas & Terverifikasi';
      case PaymentStatus.rejected:
        return 'Ditolak Petugas';
      case PaymentStatus.refunded:
        return 'Dikembalikan';
    }
  }

  PaymentModel copyWith({
    String? paymentId,
    String? loanId,
    String? userId,
    String? userName,
    int? amount,
    int? adminFee,
    PaymentMethod? method,
    PaymentStatus? status,
    String? proofUrl,
    String? proofNote,
    String? verifiedBy,
    DateTime? verifiedAt,
    DateTime? createdAt,
    String? referenceCode,
  }) {
    return PaymentModel(
      paymentId: paymentId ?? this.paymentId,
      loanId: loanId ?? this.loanId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      amount: amount ?? this.amount,
      adminFee: adminFee ?? this.adminFee,
      method: method ?? this.method,
      status: status ?? this.status,
      proofUrl: proofUrl ?? this.proofUrl,
      proofNote: proofNote ?? this.proofNote,
      verifiedBy: verifiedBy ?? this.verifiedBy,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      createdAt: createdAt ?? this.createdAt,
      referenceCode: referenceCode ?? this.referenceCode,
    );
  }
}
