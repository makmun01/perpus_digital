import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String? _customBaseUrl;
  String? lastError;

  /// Cross-platform base URL:
  /// - Custom URL from App Settings (useful for real Android devices on LAN)
  /// - Android Emulator maps host localhost to 10.0.2.2
  /// - Web, iOS Simulator, and Desktop use localhost
  String get baseUrl {
    if (_customBaseUrl != null && _customBaseUrl!.trim().isNotEmpty) {
      return _customBaseUrl!.trim().replaceAll(RegExp(r'/+$'), '');
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  void setCustomBaseUrl(String? url) {
    _customBaseUrl = (url == null || url.trim().isEmpty) ? null : url.trim();
  }

  static const Duration _timeout = Duration(seconds: 4);

  Future<bool> checkBackendHealth() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/api/health'))
          .timeout(_timeout);
      if (response.statusCode == 200) {
        lastError = null;
        return true;
      }
      lastError = 'Server merespons dengan status ${response.statusCode}';
      return false;
    } catch (e) {
      lastError = 'Tidak dapat terhubung ke $baseUrl';
      return false;
    }
  }

  Future<Map<String, dynamic>?> loginUser({
    required String email,
    String? name,
    String? phone,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/auth/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email,
              if (name != null) 'name': name,
              if (phone != null) 'phone': phone,
            }),
          )
          .timeout(_timeout);
      if (response.statusCode == 200) {
        lastError = null;
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      lastError = 'Gagal login (${response.statusCode})';
    } catch (_) {
      lastError = 'Server offline, menggunakan sesi lokal';
    }
    return null;
  }

  Future<Map<String, dynamic>?> registerMember({
    required String name,
    required String email,
    required String phone,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/auth/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': name,
              'email': email,
              'phone': phone,
            }),
          )
          .timeout(_timeout);
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 201 || response.statusCode == 200) {
        lastError = null;
        return body;
      }
      lastError = body['error']?.toString() ?? 'Registrasi gagal (${response.statusCode})';
      return {'error': lastError};
    } catch (_) {
      lastError = 'Server offline, registrasi disimpan lokal';
    }
    return null;
  }

  Future<Map<String, dynamic>?> updateUserProfile({
    required String uid,
    String? name,
    String? phone,
    String? email,
  }) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl/api/users/$uid'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              if (name != null) 'name': name,
              if (phone != null) 'phone': phone,
              if (email != null) 'email': email,
            }),
          )
          .timeout(_timeout);
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  Future<List<Map<String, dynamic>>?> fetchBooks({
    String? query,
    String? category,
    bool onlyAvailable = false,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/api/books').replace(queryParameters: {
        if (query != null && query.isNotEmpty) 'q': query,
        if (category != null && category != 'Semua Kategori') 'category': category,
        if (onlyAvailable) 'only_available': 'true',
      });
      final response = await http.get(uri).timeout(_timeout);
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return (json['data'] as List<dynamic>).cast<Map<String, dynamic>>();
      }
    } catch (_) {
      // Fallback handled by AppStateProvider
    }
    return null;
  }

  Future<Map<String, dynamic>?> createBook(Map<String, dynamic> bookJson) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/books'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(bookJson),
          )
          .timeout(_timeout);
      if (response.statusCode == 201) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  Future<bool> updateBook(String bookId, Map<String, dynamic> bookJson) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl/api/books/$bookId'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(bookJson),
          )
          .timeout(_timeout);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteBook(String bookId) async {
    try {
      final response = await http
          .delete(Uri.parse('$baseUrl/api/books/$bookId'))
          .timeout(_timeout);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>?> fetchLoans({String? userId}) async {
    try {
      final uri = Uri.parse('$baseUrl/api/loans').replace(queryParameters: {
        if (userId != null) 'user_id': userId,
      });
      final response = await http.get(uri).timeout(_timeout);
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return (json['data'] as List<dynamic>).cast<Map<String, dynamic>>();
      }
    } catch (_) {}
    return null;
  }

  Future<List<Map<String, dynamic>>?> fetchPayments() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/api/payments'))
          .timeout(_timeout);
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return (json['data'] as List<dynamic>).cast<Map<String, dynamic>>();
      }
    } catch (_) {}
    return null;
  }

  Future<List<Map<String, dynamic>>?> fetchAccessCodes({String? userId}) async {
    try {
      final uri = Uri.parse('$baseUrl/api/access-codes').replace(queryParameters: {
        if (userId != null) 'user_id': userId,
      });
      final response = await http.get(uri).timeout(_timeout);
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return (json['data'] as List<dynamic>).cast<Map<String, dynamic>>();
      }
    } catch (_) {}
    return null;
  }

  Future<List<Map<String, dynamic>>?> fetchNotifications({String? userId}) async {
    try {
      final uri = Uri.parse('$baseUrl/api/notifications').replace(queryParameters: {
        if (userId != null) 'user_id': userId,
      });
      final response = await http.get(uri).timeout(_timeout);
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return (json['data'] as List<dynamic>).cast<Map<String, dynamic>>();
      }
    } catch (_) {}
    return null;
  }

  Future<bool> markNotificationRead(String notifId) async {
    try {
      final response = await http
          .put(Uri.parse('$baseUrl/api/notifications/$notifId/read'))
          .timeout(_timeout);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> createLoan({
    required String userId,
    required String userName,
    required String bookId,
    required int durationDays,
    required String paymentMethod,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/loans'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'userId': userId,
              'userName': userName,
              'bookId': bookId,
              'durationDays': durationDays,
              'paymentMethod': paymentMethod,
            }),
          )
          .timeout(_timeout);
      if (response.statusCode == 201) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  Future<bool> submitPaymentProof({
    required String paymentId,
    String? note,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/payments/$paymentId/proof'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'note': note ?? 'Bukti pembayaran berhasil diunggah oleh anggota.',
            }),
          )
          .timeout(_timeout);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> verifyPayment({
    required String paymentId,
    required bool isApproved,
    String? note,
    String? verifiedBy,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/payments/$paymentId/verify'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'isApproved': isApproved,
              'note': note ?? 'Diverifikasi',
              'verifiedBy': verifiedBy ?? 'Admin',
            }),
          )
          .timeout(_timeout);
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  Future<bool> validateAccessCode(String code) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/access-codes/validate'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'code': code}),
          )
          .timeout(_timeout);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> returnBook(String loanId) async {
    try {
      final response = await http
          .put(Uri.parse('$baseUrl/api/loans/$loanId/return'))
          .timeout(_timeout);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
