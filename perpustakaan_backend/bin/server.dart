import 'dart:convert';
import 'dart:io';
import 'dart:math';
import '../database/db_manager.dart';

void main(List<String> args) async {
  final port = int.tryParse(Platform.environment['PORT'] ?? '8080') ?? 8080;

  // Initialize DB file
  final scriptDir = File(Platform.script.toFilePath()).parent.parent.path;
  final dbPath = '$scriptDir/database/perpustakaan_db.json';
  await DatabaseManager().initialize(path: dbPath);

  final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  print('====================================================');
  print('📚 SERVER BACKEND PERPUSTAKAAN DIGITAL BERJALAN');
  print('🌐 URL Basis Data: http://localhost:$port');
  print('📡 Status API Health: http://localhost:$port/api/health');
  print('====================================================');

  await for (HttpRequest request in server) {
    _handleRequest(request);
  }
}

Future<void> _handleRequest(HttpRequest request) async {
  // Setup CORS
  request.response.headers.add('Access-Control-Allow-Origin', '*');
  request.response.headers.add('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS');
  request.response.headers.add('Access-Control-Allow-Headers', 'Origin, X-Requested-With, Content-Type, Accept, Authorization');
  request.response.headers.contentType = ContentType.json;

  if (request.method == 'OPTIONS') {
    request.response.statusCode = HttpStatus.ok;
    await request.response.close();
    return;
  }

  final uri = request.uri;
  final path = uri.path;
  final method = request.method;
  final db = DatabaseManager();

  try {
    // 1. Health check
    if (path == '/api/health') {
      _sendJson(request, {
        'status': 'online',
        'service': 'Perpustakaan Digital Backend REST API',
        'timestamp': DateTime.now().toIso8601String(),
        'version': '1.0.0',
      });
      return;
    }

    // 2. Auth: Login
    if (path == '/api/auth/login' && method == 'POST') {
      final body = await _readBody(request);
      final email = body['email']?.toString() ?? '';
      final users = db.getCollection('users');
      final user = users.firstWhere(
        (u) => u['email']?.toString().toLowerCase() == email.toLowerCase(),
        orElse: () => {
          'uid': 'user-${Random().nextInt(9999)}',
          'name': email.split('@').first,
          'email': email,
          'role': 'member',
          'memberNumber': 'LIB-MBR-2026-AUT',
        },
      );
      _sendJson(request, {'success': true, 'user': user});
      return;
    }

    // 3. Books: GET
    if (path == '/api/books' && method == 'GET') {
      final query = uri.queryParameters['q']?.toLowerCase() ?? '';
      final category = uri.queryParameters['category'] ?? '';
      final onlyAvailable = uri.queryParameters['only_available'] == 'true';

      var books = db.getCollection('books');
      if (query.isNotEmpty) {
        books = books.where((b) {
          final t = (b['title'] ?? '').toString().toLowerCase();
          final a = (b['author'] ?? '').toString().toLowerCase();
          final isbn = (b['isbn'] ?? '').toString().toLowerCase();
          return t.contains(query) || a.contains(query) || isbn.contains(query);
        }).toList();
      }
      if (category.isNotEmpty && category != 'Semua Kategori') {
        books = books.where((b) => b['category'] == category).toList();
      }
      if (onlyAvailable) {
        books = books.where((b) => (b['availableCopies'] as int? ?? 0) > 0 && (b['isActive'] ?? true)).toList();
      }
      _sendJson(request, {'total': books.length, 'data': books});
      return;
    }

    // 4. Books: POST (Tambah Buku)
    if (path == '/api/books' && method == 'POST') {
      final body = await _readBody(request);
      final newBook = {
        'id': 'book-${DateTime.now().millisecondsSinceEpoch}',
        'title': body['title'] ?? 'Judul Baru',
        'author': body['author'] ?? 'Anonim',
        'publisher': body['publisher'] ?? 'Pustaka',
        'year': body['year'] ?? 2026,
        'isbn': body['isbn'] ?? '978-${Random().nextInt(900000000)}',
        'category': body['category'] ?? 'Teknologi & Komputer',
        'description': body['description'] ?? '',
        'coverUrl': body['coverUrl'] ?? 'https://images.unsplash.com/photo-1544947950-fa07a98d237f?auto=format&fit=crop&w=600&q=80',
        'totalCopies': body['totalCopies'] ?? 5,
        'availableCopies': body['availableCopies'] ?? body['totalCopies'] ?? 5,
        'isActive': body['isActive'] ?? true,
        'rating': body['rating'] ?? 4.8,
        'pageCount': body['pageCount'] ?? 300,
        'loanFee': body['loanFee'] ?? 5000,
      };
      await db.insert('books', newBook);
      _sendJson(request, {'success': true, 'data': newBook}, status: HttpStatus.created);
      return;
    }

    // 5. Books: PUT & DELETE
    if (path.startsWith('/api/books/')) {
      final segments = path.split('/');
      final bookId = segments[3];

      if (segments.length == 5 && segments[4] == 'copies' && method == 'PUT') {
        final body = await _readBody(request);
        final totalCopies = body['totalCopies'] as int?;
        final availableCopies = body['availableCopies'] as int?;
        await db.update('books', 'id', bookId, {
          if (totalCopies != null) 'totalCopies': totalCopies,
          if (availableCopies != null) 'availableCopies': availableCopies,
        });
        _sendJson(request, {'success': true, 'message': 'Stok eksemplar diperbarui'});
        return;
      }

      if (method == 'PUT') {
        final body = await _readBody(request);
        final updated = await db.update('books', 'id', bookId, body);
        _sendJson(request, {'success': updated});
        return;
      }

      if (method == 'DELETE') {
        final deleted = await db.delete('books', 'id', bookId);
        _sendJson(request, {'success': deleted});
        return;
      }
    }

    // 6. Loans: GET
    if (path == '/api/loans' && method == 'GET') {
      final userId = uri.queryParameters['user_id'];
      var loans = db.getCollection('loans');
      if (userId != null) {
        loans = loans.where((l) => l['userId'] == userId).toList();
      }
      _sendJson(request, {'total': loans.length, 'data': loans});
      return;
    }

    // 7. Loans: POST (Ajukan Pinjaman & kurangi stok atomik)
    if (path == '/api/loans' && method == 'POST') {
      final body = await _readBody(request);
      final now = DateTime.now();
      final loanId = 'PJ-${now.year}-${1000 + Random().nextInt(9000)}';
      final paymentId = 'PAY-${now.year}-${1000 + Random().nextInt(9000)}';
      final durationDays = body['durationDays'] as int? ?? 7;

      final bookId = body['bookId']?.toString() ?? '';
      final books = db.getCollection('books');
      final book = books.firstWhere((b) => b['id'] == bookId, orElse: () => {});

      if (book.isEmpty || (book['availableCopies'] as int? ?? 0) <= 0) {
        _sendJson(request, {'error': 'Stok buku habis atau tidak ditemukan'}, status: HttpStatus.badRequest);
        return;
      }

      // Deduct stock atomically
      final newAvailable = (book['availableCopies'] as int) - 1;
      await db.update('books', 'id', bookId, {'availableCopies': newAvailable});

      final newLoan = {
        'loanId': loanId,
        'userId': body['userId'] ?? 'user-001',
        'userName': body['userName'] ?? 'Anggota',
        'bookId': bookId,
        'bookTitle': book['title'] ?? 'Buku Perpustakaan',
        'bookAuthor': book['author'] ?? '',
        'bookCoverUrl': book['coverUrl'] ?? '',
        'durationDays': durationDays,
        'requestedAt': now.toIso8601String(),
        'dueAt': now.add(Duration(days: durationDays)).toIso8601String(),
        'status': 'requested',
        'paymentId': paymentId,
      };
      await db.insert('loans', newLoan);

      final newPayment = {
        'paymentId': paymentId,
        'loanId': loanId,
        'userId': body['userId'] ?? 'user-001',
        'userName': body['userName'] ?? 'Anggota',
        'amount': book['loanFee'] ?? 5000,
        'adminFee': 1000,
        'method': body['paymentMethod'] ?? 'qris',
        'status': 'pending_verification',
        'createdAt': now.toIso8601String(),
        'referenceCode': 'TRX-${Random().nextInt(99999)}',
      };
      await db.insert('payments', newPayment);

      _sendJson(request, {
        'success': true,
        'loan': newLoan,
        'payment': newPayment,
      }, status: HttpStatus.created);
      return;
    }

    // 8. Loans: Return Book (Pengembalian Buku & pulihkan stok)
    if (path.startsWith('/api/loans/') && path.endsWith('/return') && method == 'PUT') {
      final loanId = path.split('/')[3];
      final loans = db.getCollection('loans');
      final loan = loans.firstWhere((l) => l['loanId'] == loanId, orElse: () => {});

      if (loan.isEmpty) {
        _sendJson(request, {'error': 'Loan not found'}, status: HttpStatus.notFound);
        return;
      }

      await db.update('loans', 'loanId', loanId, {
        'status': 'returned',
        'returnedAt': DateTime.now().toIso8601String(),
      });

      // Restore book stock
      final bookId = loan['bookId']?.toString();
      if (bookId != null) {
        final books = db.getCollection('books');
        final book = books.firstWhere((b) => b['id'] == bookId, orElse: () => {});
        if (book.isNotEmpty) {
          final maxCopies = book['totalCopies'] as int? ?? 1;
          final currentAvailable = book['availableCopies'] as int? ?? 0;
          await db.update('books', 'id', bookId, {
            'availableCopies': min(maxCopies, currentAvailable + 1),
          });
        }
      }

      _sendJson(request, {'success': true, 'message': 'Buku berhasil dikembalikan'});
      return;
    }

    // 9. Payments: GET
    if (path == '/api/payments' && method == 'GET') {
      final payments = db.getCollection('payments');
      _sendJson(request, {'total': payments.length, 'data': payments});
      return;
    }

    // 10. Payments: POST /api/payments/:id/verify (Setujui & terbitkan Access Code)
    if (path.startsWith('/api/payments/') && path.endsWith('/verify') && method == 'POST') {
      final paymentId = path.split('/')[3];
      final body = await _readBody(request);
      final isApproved = body['isApproved'] as bool? ?? true;
      final note = body['note']?.toString() ?? 'Diverifikasi oleh petugas';

      final payments = db.getCollection('payments');
      final payment = payments.firstWhere((p) => p['paymentId'] == paymentId, orElse: () => {});

      if (payment.isEmpty) {
        _sendJson(request, {'error': 'Payment not found'}, status: HttpStatus.notFound);
        return;
      }

      final now = DateTime.now();

      if (isApproved) {
        await db.update('payments', 'paymentId', paymentId, {
          'status': 'paid',
          'verifiedBy': body['verifiedBy'] ?? 'Petugas Perpustakaan',
          'verifiedAt': now.toIso8601String(),
          'proofNote': note,
        });

        // Generate Unique Access Code (FR-08 & FR-10)
        final codeRaw = 'LIB-${1000 + Random().nextInt(9000)}-${String.fromCharCode(65 + Random().nextInt(26))}${String.fromCharCode(65 + Random().nextInt(26))}';
        final newAccessCode = {
          'codeId': 'AC-${Random().nextInt(99999)}',
          'loanId': payment['loanId'],
          'userId': payment['userId'],
          'code': codeRaw,
          'issuedAt': now.toIso8601String(),
          'expiresAt': now.add(const Duration(hours: 48)).toIso8601String(),
          'status': 'active',
          'qrPayload': 'https://perpustakaan.id/validate?code=$codeRaw&loan=${payment['loanId']}',
        };
        await db.insert('accessCodes', newAccessCode);

        // Update loan status to ready_for_pickup
        await db.update('loans', 'loanId', payment['loanId']?.toString() ?? '', {
          'status': 'ready_for_pickup',
          'approvedAt': now.toIso8601String(),
          'accessCodeId': newAccessCode['codeId'],
        });

        _sendJson(request, {
          'success': true,
          'message': 'Pembayaran disetujui & kode akses diterbitkan',
          'accessCode': newAccessCode,
        });
      } else {
        await db.update('payments', 'paymentId', paymentId, {
          'status': 'rejected',
          'verifiedAt': now.toIso8601String(),
          'proofNote': note,
        });
        await db.update('loans', 'loanId', payment['loanId']?.toString() ?? '', {
          'status': 'rejected',
          'rejectionReason': note,
        });
        _sendJson(request, {'success': true, 'message': 'Pembayaran ditolak'});
      }
      return;
    }

    // 11. Access Code: Validate
    if (path == '/api/access-codes/validate' && method == 'POST') {
      final body = await _readBody(request);
      final codeInput = body['code']?.toString().trim().toUpperCase() ?? '';

      final codes = db.getCollection('accessCodes');
      final codeItem = codes.firstWhere((c) => c['code']?.toString().toUpperCase() == codeInput, orElse: () => {});

      if (codeItem.isEmpty || codeItem['status'] != 'active') {
        _sendJson(request, {'valid': false, 'message': 'Kode tidak ditemukan atau sudah tidak aktif'}, status: HttpStatus.badRequest);
        return;
      }

      final now = DateTime.now();
      await db.update('accessCodes', 'codeId', codeItem['codeId']?.toString() ?? '', {
        'status': 'used',
        'usedAt': now.toIso8601String(),
      });

      // Update loan status to borrowed
      await db.update('loans', 'loanId', codeItem['loanId']?.toString() ?? '', {
        'status': 'borrowed',
        'borrowedAt': now.toIso8601String(),
      });

      _sendJson(request, {'valid': true, 'message': 'Kode valid! Buku diserahkan kepada peminjam.'});
      return;
    }

    // 12. Stats
    if (path == '/api/stats' && method == 'GET') {
      final books = db.getCollection('books');
      final loans = db.getCollection('loans');
      final payments = db.getCollection('payments');

      final totalCopies = books.fold<int>(0, (sum, b) => sum + (b['totalCopies'] as int? ?? 0));
      final availableCopies = books.fold<int>(0, (sum, b) => sum + (b['availableCopies'] as int? ?? 0));
      final activeLoans = loans.where((l) => l['status'] == 'borrowed').length;
      final pendingPayments = payments.where((p) => p['status'] == 'pending_verification').length;

      _sendJson(request, {
        'totalBooks': books.length,
        'totalCopies': totalCopies,
        'availableCopies': availableCopies,
        'activeLoans': activeLoans,
        'pendingPayments': pendingPayments,
      });
      return;
    }

    // 404 Not Found
    _sendJson(request, {'error': 'Endpoint tidak ditemukan', 'path': path}, status: HttpStatus.notFound);
  } catch (e, stack) {
    print('Error processing request: $e\n$stack');
    _sendJson(request, {'error': e.toString()}, status: HttpStatus.internalServerError);
  }
}

Future<Map<String, dynamic>> _readBody(HttpRequest request) async {
  final content = await utf8.decoder.bind(request).join();
  if (content.isEmpty) return {};
  return jsonDecode(content) as Map<String, dynamic>;
}

void _sendJson(HttpRequest request, dynamic data, {int status = HttpStatus.ok}) {
  request.response.statusCode = status;
  request.response.write(jsonEncode(data));
  request.response.close();
}
