import 'dart:convert';
import 'dart:io';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String baseUrl = 'http://localhost:8080';
  final HttpClient _client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 3);

  Future<bool> checkBackendHealth() async {
    try {
      final request = await _client.getUrl(Uri.parse('$baseUrl/api/health'));
      final response = await request.close();
      return response.statusCode == HttpStatus.ok;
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
      final request = await _client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode == HttpStatus.ok) {
        final body = await response.transform(utf8.decoder).join();
        final json = jsonDecode(body) as Map<String, dynamic>;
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
      final request = await _client.postUrl(Uri.parse('$baseUrl/api/loans'));
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode({
        'userId': userId,
        'userName': userName,
        'bookId': bookId,
        'durationDays': durationDays,
        'paymentMethod': paymentMethod,
      }));
      final response = await request.close();
      if (response.statusCode == HttpStatus.created) {
        final body = await response.transform(utf8.decoder).join();
        return jsonDecode(body) as Map<String, dynamic>;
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
      final request = await _client.postUrl(Uri.parse('$baseUrl/api/payments/$paymentId/verify'));
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode({
        'isApproved': isApproved,
        'note': note ?? 'Diverifikasi',
        'verifiedBy': verifiedBy ?? 'Admin',
      }));
      final response = await request.close();
      return response.statusCode == HttpStatus.ok;
    } catch (_) {
      return false;
    }
  }

  Future<bool> validateAccessCode(String code) async {
    try {
      final request = await _client.postUrl(Uri.parse('$baseUrl/api/access-codes/validate'));
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode({'code': code}));
      final response = await request.close();
      return response.statusCode == HttpStatus.ok;
    } catch (_) {
      return false;
    }
  }

  Future<bool> returnBook(String loanId) async {
    try {
      final request = await _client.putUrl(Uri.parse('$baseUrl/api/loans/$loanId/return'));
      final response = await request.close();
      return response.statusCode == HttpStatus.ok;
    } catch (_) {
      return false;
    }
  }
}
