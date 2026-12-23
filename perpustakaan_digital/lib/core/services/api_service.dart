import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  /// Cross-platform base URL:
  /// - Android Emulator maps host localhost to 10.0.2.2
  /// - Web, iOS Simulator, and Desktop use localhost
  String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  static const Duration _timeout = Duration(seconds: 3);

  Future<bool> checkBackendHealth() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/api/health'))
          .timeout(_timeout);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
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

  Future<bool> verifyPayment({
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
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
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
