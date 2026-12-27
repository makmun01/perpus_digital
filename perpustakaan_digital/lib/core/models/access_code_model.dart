enum AccessCodeStatus {
  active,
  used,
  expired,
  revoked,
}

class AccessCodeModel {
  final String codeId;
  final String loanId;
  final String userId;
  final String code; // e.g. "LIB-8924-XQ"
  final DateTime issuedAt;
  final DateTime expiresAt;
  final DateTime? usedAt;
  final AccessCodeStatus status;
  final String qrPayload;

  const AccessCodeModel({
    required this.codeId,
    required this.loanId,
    required this.userId,
    required this.code,
    required this.issuedAt,
    required this.expiresAt,
    this.usedAt,
    required this.status,
    required this.qrPayload,
  });

  factory AccessCodeModel.fromJson(Map<String, dynamic> json) {
    final statusStr = json['status']?.toString() ?? 'active';
    final parsedStatus = AccessCodeStatus.values.firstWhere(
      (s) => s.name == statusStr,
      orElse: () => AccessCodeStatus.active,
    );
    return AccessCodeModel(
      codeId: json['codeId']?.toString() ?? '',
      loanId: json['loanId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      issuedAt: DateTime.tryParse(json['issuedAt']?.toString() ?? '') ?? DateTime.now(),
      expiresAt: DateTime.tryParse(json['expiresAt']?.toString() ?? '') ?? DateTime.now().add(const Duration(hours: 48)),
      usedAt: json['usedAt'] != null ? DateTime.tryParse(json['usedAt'].toString()) : null,
      status: parsedStatus,
      qrPayload: json['qrPayload']?.toString() ?? '',
    );
  }

  bool get isValid => status == AccessCodeStatus.active && DateTime.now().isBefore(expiresAt);

  String get statusDisplayName {
    switch (status) {
      case AccessCodeStatus.active:
        return 'Aktif & Siap Digunakan';
      case AccessCodeStatus.used:
        return 'Sudah Digunakan';
      case AccessCodeStatus.expired:
        return 'Kedaluwarsa';
      case AccessCodeStatus.revoked:
        return 'Dibatalkan';
    }
  }

  AccessCodeModel copyWith({
    String? codeId,
    String? loanId,
    String? userId,
    String? code,
    DateTime? issuedAt,
    DateTime? expiresAt,
    DateTime? usedAt,
    AccessCodeStatus? status,
    String? qrPayload,
  }) {
    return AccessCodeModel(
      codeId: codeId ?? this.codeId,
      loanId: loanId ?? this.loanId,
      userId: userId ?? this.userId,
      code: code ?? this.code,
      issuedAt: issuedAt ?? this.issuedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      usedAt: usedAt ?? this.usedAt,
      status: status ?? this.status,
      qrPayload: qrPayload ?? this.qrPayload,
    );
  }
}
