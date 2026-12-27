import 'dart:math';
import 'package:flutter/material.dart';
import '../models/book_model.dart';
import '../models/loan_model.dart';
import '../models/notification_model.dart';
import '../models/payment_model.dart';
import '../models/access_code_model.dart';
import '../models/user_model.dart';
import 'api_service.dart';
import 'mock_database_service.dart';

class AppStateScope extends InheritedNotifier<AppStateProvider> {
  const AppStateScope({
    super.key,
    required AppStateProvider notifier,
    required super.child,
  }) : super(notifier: notifier);

  static AppStateProvider of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope found in context');
    return scope!.notifier!;
  }
}

class AppStateProvider extends ChangeNotifier {
  // Current user & authentication state
  List<UserModel> _users = [];
  late UserModel _currentUser;
  late UserModel _lastMemberUser;
  late UserModel _adminUser;
  bool _isAuthenticated = true;

  // Books
  List<BookModel> _books = [];
  String _searchQuery = '';
  String _selectedCategory = 'Semua Kategori';
  bool _onlyAvailableFilter = false;

  // Loans, Payments, Access Codes, Notifications
  List<LoanModel> _loans = [];
  List<PaymentModel> _payments = [];
  List<AccessCodeModel> _accessCodes = [];
  List<NotificationModel> _notifications = [];

  // Backend & App Settings state
  final ApiService _api = ApiService();
  bool _isBackendOnline = false;
  bool _isSyncing = false;
  bool _disposed = false;
  String? _lastSyncError;
  bool _notificationsEnabled = true;
  bool _dueReminderEnabled = true;
  double _ebookFontSize = 16.0;
  String _ebookThemeMode = 'light'; // 'light', 'sepia', 'dark'

  // Temporary loan creation workflow state (for member flow)
  BookModel? _activeBorrowBook;
  int _selectedDurationDays = 7;
  PaymentMethod _selectedPaymentMethod = PaymentMethod.qris;
  LoanModel? _currentCreatedLoan;
  PaymentModel? _currentCreatedPayment;

  AppStateProvider({bool autoSync = true}) {
    _initializeData();
    if (autoSync) {
      syncFromBackend();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) {
      super.notifyListeners();
    }
  }

  void _initializeData() {
    _users = List.from(MockDatabaseService.initialUsers);
    _adminUser = _users.firstWhere((u) => u.isAdmin);
    _currentUser = _users.firstWhere((u) => !u.isAdmin);
    _lastMemberUser = _currentUser;

    _books = List.from(MockDatabaseService.initialBooks);
    _loans = List.from(MockDatabaseService.initialLoans);
    _payments = List.from(MockDatabaseService.initialPayments);
    _accessCodes = List.from(MockDatabaseService.initialAccessCodes);
    _notifications = List.from(MockDatabaseService.initialNotifications);
  }

  // Helper to parse human-friendly capitalized name from an email address
  static String deriveNameFromEmail(String email) {
    if (!email.contains('@')) {
      final clean = email.trim();
      return clean.isNotEmpty ? clean : 'Pengguna Perpustakaan';
    }
    final rawUser = email.split('@').first.trim();
    final parts = rawUser.split(RegExp(r'[._\-+]'));
    final words = parts
        .where((p) => p.trim().isNotEmpty)
        .map((p) => p.trim())
        .map((p) => p[0].toUpperCase() + (p.length > 1 ? p.substring(1).toLowerCase() : ''))
        .toList();
    if (words.isEmpty) return 'Pengguna Perpustakaan';
    return words.join(' ');
  }

  // Getters
  UserModel get currentUser => _currentUser;
  List<UserModel> get availableMembers => _users.where((u) => !u.isAdmin).toList();
  bool get isAuthenticated => _isAuthenticated;
  bool get isAdminMode => _currentUser.isAdmin;
  List<BookModel> get allBooks => _books;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  bool get onlyAvailableFilter => _onlyAvailableFilter;

  List<LoanModel> get allLoans => _loans;
  List<PaymentModel> get allPayments => _payments;
  List<AccessCodeModel> get allAccessCodes => _accessCodes;
  List<NotificationModel> get memberNotifications =>
      _notifications.where((n) => n.userId == _currentUser.uid).toList();
  int get unreadNotificationCount =>
      memberNotifications.where((n) => !n.isRead).length;

  bool get isBackendOnline => _isBackendOnline;
  bool get isSyncing => _isSyncing;
  String? get lastSyncError => _lastSyncError;
  String get apiBaseUrl => _api.baseUrl;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get dueReminderEnabled => _dueReminderEnabled;
  double get ebookFontSize => _ebookFontSize;
  String get ebookThemeMode => _ebookThemeMode;

  BookModel? get activeBorrowBook => _activeBorrowBook;
  int get selectedDurationDays => _selectedDurationDays;
  PaymentMethod get selectedPaymentMethod => _selectedPaymentMethod;
  LoanModel? get currentCreatedLoan => _currentCreatedLoan;
  PaymentModel? get currentCreatedPayment => _currentCreatedPayment;

  // Filtered books for catalog and search
  List<BookModel> get filteredBooks {
    return _books.where((book) {
      final matchesQuery = _searchQuery.isEmpty ||
          book.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          book.author.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          book.isbn.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesCategory = _selectedCategory == 'Semua Kategori' ||
          book.category.toLowerCase() == _selectedCategory.toLowerCase();

      final matchesAvailability = !_onlyAvailableFilter || book.isAvailable;

      return matchesQuery && matchesCategory && matchesAvailability;
    }).toList();
  }

  // Loans for current member
  List<LoanModel> get memberLoans {
    return _loans.where((loan) => loan.userId == _currentUser.uid).toList();
  }

  // Active loans for member
  List<LoanModel> get memberActiveLoans {
    return memberLoans.where((loan) =>
        loan.status == LoanStatus.requested ||
        loan.status == LoanStatus.approved ||
        loan.status == LoanStatus.ready_for_pickup ||
        loan.status == LoanStatus.borrowed).toList();
  }

  // Pending payments for admin verification
  List<PaymentModel> get pendingVerificationPayments {
    return _payments
        .where((p) => p.status == PaymentStatus.pending_verification)
        .toList();
  }

  // Stats for Admin Dashboard
  int get totalBooksCount => _books.fold(0, (sum, b) => sum + b.totalCopies);
  int get availableBooksCount => _books.fold(0, (sum, b) => sum + b.availableCopies);
  int get activeLoansCount => _loans.where((l) => l.status == LoanStatus.borrowed).length;
  int get pendingRequestsCount => _loans.where((l) => l.status == LoanStatus.requested).length;
  int get pendingPaymentsCount => pendingVerificationPayments.length;
  int get overdueLoansCount => _loans.where((l) => l.status == LoanStatus.overdue).length;

  // --- Auth Actions ---
  void loginMember({
    required String email,
    String? name,
    String? phone,
    String? memberNumber,
  }) {
    final cleanEmail = email.trim().toLowerCase();
    final existingIndex = _users.indexWhere(
      (u) => !u.isAdmin && u.email.trim().toLowerCase() == cleanEmail,
    );

    if (existingIndex != -1) {
      final existingUser = _users[existingIndex];
      final resolvedName = (name != null && name.trim().isNotEmpty)
          ? name.trim()
          : existingUser.name;
      _currentUser = existingUser.copyWith(
        name: resolvedName,
        email: email.trim(),
        phone: phone ?? existingUser.phone,
      );
      _users[existingIndex] = _currentUser;
    } else {
      final derivedName = (name != null && name.trim().isNotEmpty)
          ? name.trim()
          : deriveNameFromEmail(email);
      final randomNum = (100 + Random().nextInt(900)).toString();
      final newUser = UserModel(
        uid: 'user-${DateTime.now().millisecondsSinceEpoch % 100000}',
        name: derivedName,
        email: email.trim(),
        phone: phone ?? '0812${Random().nextInt(89999999) + 10000000}',
        role: UserRole.member,
        memberNumber: memberNumber ?? 'LIB-MBR-${DateTime.now().year}-$randomNum',
        avatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=250&q=80',
        createdAt: DateTime.now(),
        isActive: true,
      );
      _users.add(newUser);
      _currentUser = newUser;
    }

    _lastMemberUser = _currentUser;
    _isAuthenticated = true;
    notifyListeners();

    // Sync with backend in background
    _api.loginUser(
      email: _currentUser.email,
      name: _currentUser.name,
      phone: _currentUser.phone,
    ).then((res) {
      if (res != null && res['user'] is Map) {
        final serverUser = UserModel.fromJson(Map<String, dynamic>.from(res['user'] as Map));
        if (!serverUser.isAdmin) {
          _currentUser = serverUser;
          _lastMemberUser = serverUser;
          final idx = _users.indexWhere((u) => u.email.toLowerCase() == serverUser.email.toLowerCase());
          if (idx != -1) {
            _users[idx] = serverUser;
          } else {
            _users.add(serverUser);
          }
          syncFromBackend();
        }
      }
    });
  }

  Future<String?> registerMember({
    required String name,
    required String email,
    required String phone,
  }) async {
    final res = await _api.registerMember(name: name, email: email, phone: phone);
    if (res != null && res['error'] != null) {
      return res['error'].toString();
    }
    if (res != null && res['user'] is Map) {
      final serverUser = UserModel.fromJson(Map<String, dynamic>.from(res['user'] as Map));
      _users.add(serverUser);
      _currentUser = serverUser;
      _lastMemberUser = serverUser;
      _isAuthenticated = true;
      await syncFromBackend();
      notifyListeners();
      return null;
    }

    // Offline fallback
    loginMember(email: email, name: name, phone: phone);
    _addLocalNotification(
      userId: _currentUser.uid,
      title: 'Selamat Datang di Perpustakaan Digital',
      message: 'Akun anggota ${_currentUser.memberNumber} berhasil didaftarkan.',
      type: NotificationType.system,
    );
    return null;
  }

  void selectMemberAccount(UserModel user) {
    _currentUser = user;
    _lastMemberUser = user;
    _isAuthenticated = true;
    notifyListeners();
  }

  void loginSocial(String provider, {String? customName, String? customEmail}) {
    final defaultName = provider == 'Google' ? 'Ahmad Fauzi (Google)' : 'Siti Nurhaliza (Apple)';
    final defaultEmail = provider == 'Google' ? 'ahmad.fauzi@gmail.com' : 'siti.nurhaliza@apple.com';

    loginMember(
      email: customEmail ?? defaultEmail,
      name: customName ?? defaultName,
    );
  }

  void loginAdmin({String email = 'admin.library@perpustakaan.id', String? name}) {
    _currentUser = (name != null && name.trim().isNotEmpty)
        ? _adminUser.copyWith(name: name.trim(), email: email.trim())
        : _adminUser.copyWith(email: email.trim());
    _isAuthenticated = true;
    notifyListeners();
  }

  void updateUserProfile({String? name, String? phone, String? email}) {
    _currentUser = _currentUser.copyWith(
      name: (name != null && name.trim().isNotEmpty) ? name.trim() : _currentUser.name,
      phone: (phone != null && phone.trim().isNotEmpty) ? phone.trim() : _currentUser.phone,
      email: (email != null && email.trim().isNotEmpty) ? email.trim() : _currentUser.email,
    );
    final idx = _users.indexWhere((u) => u.uid == _currentUser.uid);
    if (idx != -1) {
      _users[idx] = _currentUser;
    }
    if (!_currentUser.isAdmin) {
      _lastMemberUser = _currentUser;
    }
    notifyListeners();
    _api.updateUserProfile(
      uid: _currentUser.uid,
      name: _currentUser.name,
      phone: _currentUser.phone,
      email: _currentUser.email,
    );
  }

  void switchRole() {
    if (_currentUser.isAdmin) {
      _currentUser = _lastMemberUser;
    } else {
      _lastMemberUser = _currentUser;
      _currentUser = _adminUser;
    }
    notifyListeners();
  }

  void logout() {
    _isAuthenticated = false;
    notifyListeners();
  }

  // --- Search & Filter Actions ---
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void toggleOnlyAvailable(bool val) {
    _onlyAvailableFilter = val;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedCategory = 'Semua Kategori';
    _onlyAvailableFilter = false;
    notifyListeners();
  }

  // --- Member Borrow Flow ---
  void startBorrowWorkflow(BookModel book) {
    _activeBorrowBook = book;
    _selectedDurationDays = 7;
    _selectedPaymentMethod = PaymentMethod.qris;
    _currentCreatedLoan = null;
    _currentCreatedPayment = null;
    notifyListeners();
  }

  void setLoanDuration(int days) {
    _selectedDurationDays = days;
    notifyListeners();
  }

  void setPaymentMethod(PaymentMethod method) {
    _selectedPaymentMethod = method;
    notifyListeners();
  }

  // Creates the loan request and associated payment record
  LoanModel submitLoanRequest() {
    final book = _activeBorrowBook;
    if (book == null) {
      throw StateError('Tidak ada buku yang dipilih untuk dipinjam.');
    }
    if (!book.isAvailable) {
      throw StateError('Stok buku "${book.title}" sedang habis.');
    }
    if (memberActiveLoans.length >= 5) {
      throw StateError('Batas maksimal 5 pinjaman aktif telah tercapai.');
    }
    final now = DateTime.now();
    final loanId = 'PJ-${now.year}-${(1000 + Random().nextInt(9000))}';
    final paymentId = 'PAY-${now.year}-${(1000 + Random().nextInt(9000))}';

    final dueAt = now.add(Duration(days: _selectedDurationDays));

    final newLoan = LoanModel(
      loanId: loanId,
      userId: _currentUser.uid,
      userName: _currentUser.name,
      bookId: book.id,
      bookTitle: book.title,
      bookAuthor: book.author,
      bookCoverUrl: book.coverUrl,
      durationDays: _selectedDurationDays,
      requestedAt: now,
      dueAt: dueAt,
      status: LoanStatus.requested,
      paymentId: paymentId,
    );

    final newPayment = PaymentModel(
      paymentId: paymentId,
      loanId: loanId,
      userId: _currentUser.uid,
      userName: _currentUser.name,
      amount: book.loanFee,
      adminFee: 1000,
      method: _selectedPaymentMethod,
      status: PaymentStatus.unpaid,
      createdAt: now,
      referenceCode: '${_selectedPaymentMethod.name.toUpperCase()}-${Random().nextInt(99999)}',
    );

    _loans.insert(0, newLoan);
    _payments.insert(0, newPayment);
    _currentCreatedLoan = newLoan;
    _currentCreatedPayment = newPayment;

    // Reduce available stock atomically as per PRD rule
    final bookIndex = _books.indexWhere((b) => b.id == book.id);
    if (bookIndex != -1) {
      final currentBook = _books[bookIndex];
      if (currentBook.availableCopies > 0) {
        _books[bookIndex] = currentBook.copyWith(
          availableCopies: currentBook.availableCopies - 1,
        );
      }
    }

    _addLocalNotification(
      userId: _currentUser.uid,
      title: 'Permintaan Peminjaman Dibuat',
      message: 'Peminjaman "${book.title}" ($loanId) menunggu penyelesaian pembayaran.',
      type: NotificationType.loan,
      loanId: loanId,
    );

    // Sync loan creation with backend
    _api.createLoan(
      userId: _currentUser.uid,
      userName: _currentUser.name,
      bookId: book.id,
      durationDays: _selectedDurationDays,
      paymentMethod: _selectedPaymentMethod.name,
    ).then((res) {
      if (res != null && res['loan'] is Map && res['payment'] is Map) {
        final serverLoan = LoanModel.fromJson(Map<String, dynamic>.from(res['loan'] as Map));
        final serverPay = PaymentModel.fromJson(Map<String, dynamic>.from(res['payment'] as Map));
        final lIdx = _loans.indexWhere((l) => l.loanId == loanId);
        if (lIdx != -1) _loans[lIdx] = serverLoan;
        final pIdx = _payments.indexWhere((p) => p.paymentId == paymentId);
        if (pIdx != -1) _payments[pIdx] = serverPay;
        if (_currentCreatedLoan?.loanId == loanId) _currentCreatedLoan = serverLoan;
        if (_currentCreatedPayment?.paymentId == paymentId) _currentCreatedPayment = serverPay;
        notifyListeners();
      }
    });

    notifyListeners();
    return newLoan;
  }

  // Member confirms payment submission (e.g. uploaded proof or marked transfer made)
  void submitPaymentProof(String paymentId, {String? note}) {
    final index = _payments.indexWhere((p) => p.paymentId == paymentId);
    if (index != -1) {
      _payments[index] = _payments[index].copyWith(
        status: PaymentStatus.pending_verification,
        proofUrl: 'https://images.unsplash.com/photo-1554224155-8d04cb21cd6c?auto=format&fit=crop&w=400&q=80',
        proofNote: note ?? 'Bukti pembayaran berhasil diunggah oleh anggota.',
      );
      if (_currentCreatedPayment?.paymentId == paymentId) {
        _currentCreatedPayment = _payments[index];
      }
      _api.submitPaymentProof(paymentId: paymentId, note: note);
      notifyListeners();
    }
  }

  // --- Admin Actions ---
  // 1. Verify Payment & Generate Access Code ONLY when Paid!
  void verifyPayment(String paymentId, {required bool isApproved, String? note}) {
    final pIndex = _payments.indexWhere((p) => p.paymentId == paymentId);
    if (pIndex == -1) return;

    final payment = _payments[pIndex];
    final loanIndex = _loans.indexWhere((l) => l.loanId == payment.loanId);

    if (isApproved) {
      final now = DateTime.now();
      _payments[pIndex] = payment.copyWith(
        status: PaymentStatus.paid,
        verifiedBy: _currentUser.name,
        verifiedAt: now,
        proofNote: note ?? 'Pembayaran telah diverifikasi valid oleh admin/petugas perpustakaan.',
      );

      // Generate unique random Access Code
      final codeRaw = 'LIB-${(1000 + Random().nextInt(9000))}-${String.fromCharCode(65 + Random().nextInt(26))}${String.fromCharCode(65 + Random().nextInt(26))}';
      final accessCode = AccessCodeModel(
        codeId: 'AC-${Random().nextInt(99999)}',
        loanId: payment.loanId,
        userId: payment.userId,
        code: codeRaw,
        issuedAt: now,
        expiresAt: now.add(const Duration(hours: 48)),
        status: AccessCodeStatus.active,
        qrPayload: 'https://perpustakaan.id/validate?code=$codeRaw&loan=${payment.loanId}',
      );
      _accessCodes.insert(0, accessCode);

      if (loanIndex != -1) {
        _loans[loanIndex] = _loans[loanIndex].copyWith(
          status: LoanStatus.ready_for_pickup,
          approvedAt: now,
          approvedBy: _currentUser.name,
          accessCodeId: accessCode.codeId,
        );
      }
      _addLocalNotification(
        userId: payment.userId,
        title: 'Pembayaran Lunas & Kode Akses Terbit',
        message: 'Pembayaran ${payment.paymentId} disetujui. Kode Akses Anda: $codeRaw',
        type: NotificationType.payment,
        loanId: payment.loanId,
      );
    } else {
      _payments[pIndex] = payment.copyWith(
        status: PaymentStatus.rejected,
        verifiedBy: _currentUser.name,
        verifiedAt: DateTime.now(),
        proofNote: note ?? 'Bukti pembayaran tidak sah atau tidak ditemukan.',
      );

      if (loanIndex != -1) {
        _loans[loanIndex] = _loans[loanIndex].copyWith(
          status: LoanStatus.rejected,
          rejectionReason: note ?? 'Pembayaran diverifikasi tidak valid.',
        );
      }
      _addLocalNotification(
        userId: payment.userId,
        title: 'Pembayaran Ditolak',
        message: 'Pembayaran ${payment.paymentId} ditolak: ${note ?? "Bukti tidak valid."}',
        type: NotificationType.payment,
        loanId: payment.loanId,
      );
    }

    _api.verifyPayment(
      paymentId: paymentId,
      isApproved: isApproved,
      note: note,
      verifiedBy: _currentUser.name,
    );

    if (_currentCreatedPayment?.paymentId == paymentId) {
      _currentCreatedPayment = _payments[pIndex];
    }
    if (_currentCreatedLoan?.loanId == payment.loanId && loanIndex != -1) {
      _currentCreatedLoan = _loans[loanIndex];
    }

    notifyListeners();
  }

  // 2. Validate Access Code at library desk & Handover Book
  bool validateAndHandoverBook(String code) {
    final cIndex = _accessCodes.indexWhere((c) => c.code.trim().toUpperCase() == code.trim().toUpperCase());
    if (cIndex == -1) return false;

    final accessCode = _accessCodes[cIndex];
    if (!accessCode.isValid) return false;

    final now = DateTime.now();
    _accessCodes[cIndex] = accessCode.copyWith(
      status: AccessCodeStatus.used,
      usedAt: now,
    );

    final loanIndex = _loans.indexWhere((l) => l.loanId == accessCode.loanId);
    if (loanIndex != -1) {
      final currentLoan = _loans[loanIndex];
      _loans[loanIndex] = currentLoan.copyWith(
        status: LoanStatus.borrowed,
        borrowedAt: now,
        dueAt: now.add(Duration(days: currentLoan.durationDays)),
      );
    }

    _api.validateAccessCode(code);
    notifyListeners();
    return true;
  }

  // 3. Mark Loan as Returned and restore stock
  void returnBook(String loanId) {
    final loanIndex = _loans.indexWhere((l) => l.loanId == loanId);
    if (loanIndex == -1) return;

    final loan = _loans[loanIndex];
    if (loan.status != LoanStatus.borrowed &&
        loan.status != LoanStatus.overdue &&
        loan.status != LoanStatus.ready_for_pickup) {
      return;
    }
    final now = DateTime.now();

    _loans[loanIndex] = loan.copyWith(
      status: LoanStatus.returned,
      returnedAt: now,
    );

    // Restore book availability stock
    final bIndex = _books.indexWhere((b) => b.id == loan.bookId);
    if (bIndex != -1) {
      final book = _books[bIndex];
      _books[bIndex] = book.copyWith(
        availableCopies: min(book.totalCopies, book.availableCopies + 1),
      );
    }

    _addLocalNotification(
      userId: loan.userId,
      title: 'Buku Berhasil Dikembalikan',
      message: 'Pengembalian "${loan.bookTitle}" ($loanId) telah dicatat. Terima kasih!',
      type: NotificationType.returnBook,
      loanId: loanId,
    );

    _api.returnBook(loanId);
    notifyListeners();
  }

  // 4. Book Management CRUD
  void addBook(BookModel newBook) {
    _books.insert(0, newBook);
    _api.createBook(newBook.toJson());
    notifyListeners();
  }

  void editBook(BookModel updatedBook) {
    final index = _books.indexWhere((b) => b.id == updatedBook.id);
    if (index != -1) {
      _books[index] = updatedBook;
      _api.updateBook(updatedBook.id, updatedBook.toJson());
      notifyListeners();
    }
  }

  void deleteBook(String bookId) {
    _books.removeWhere((b) => b.id == bookId);
    _api.deleteBook(bookId);
    notifyListeners();
  }

  void toggleBookAvailability(String bookId) {
    final index = _books.indexWhere((b) => b.id == bookId);
    if (index != -1) {
      final current = _books[index];
      _books[index] = current.copyWith(
        isActive: !current.isActive,
      );
      notifyListeners();
    }
  }

  void updateBookCopies(String bookId, {required int totalCopies, required int availableCopies}) {
    final index = _books.indexWhere((b) => b.id == bookId);
    if (index != -1) {
      _books[index] = _books[index].copyWith(
        totalCopies: totalCopies,
        availableCopies: availableCopies,
      );
      notifyListeners();
    }
  }

  // Find helper methods
  LoanModel? getLoanById(String loanId) {
    try {
      return _loans.firstWhere((l) => l.loanId == loanId);
    } catch (_) {
      return null;
    }
  }

  PaymentModel? getPaymentByLoanId(String loanId) {
    try {
      return _payments.firstWhere((p) => p.loanId == loanId);
    } catch (_) {
      return null;
    }
  }

  AccessCodeModel? getAccessCodeByLoanId(String loanId) {
    try {
      return _accessCodes.firstWhere((c) => c.loanId == loanId);
    } catch (_) {
      return null;
    }
  }

  // --- E-Book Access Rules (PRD Section 4 & 14) ---
  bool canReadEbook(BookModel book) {
    if (!book.isEbook) return false;
    if (_currentUser.isAdmin) return true;
    return memberLoans.any((loan) =>
        loan.bookId == book.id &&
        (loan.status == LoanStatus.ready_for_pickup ||
            loan.status == LoanStatus.borrowed ||
            loan.status == LoanStatus.approved));
  }

  // --- Notifications ---
  void _addLocalNotification({
    required String userId,
    required String title,
    required String message,
    required NotificationType type,
    String? loanId,
  }) {
    if (!_notificationsEnabled) return;
    _notifications.insert(
      0,
      NotificationModel(
        id: 'notif-${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(999)}',
        userId: userId,
        title: title,
        message: message,
        type: type,
        loanId: loanId,
        isRead: false,
        createdAt: DateTime.now(),
      ),
    );
  }

  void markNotificationRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      _notifications[idx] = _notifications[idx].copyWith(isRead: true);
      _api.markNotificationRead(id);
      notifyListeners();
    }
  }

  void markAllNotificationsRead() {
    for (int i = 0; i < _notifications.length; i++) {
      if (_notifications[i].userId == _currentUser.uid && !_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
        _api.markNotificationRead(_notifications[i].id);
      }
    }
    notifyListeners();
  }

  // --- App Settings ---
  void setNotificationsEnabled(bool enabled) {
    _notificationsEnabled = enabled;
    notifyListeners();
  }

  void setDueReminderEnabled(bool enabled) {
    _dueReminderEnabled = enabled;
    notifyListeners();
  }

  void setEbookFontSize(double size) {
    _ebookFontSize = size.clamp(12.0, 24.0);
    notifyListeners();
  }

  void setEbookThemeMode(String mode) {
    _ebookThemeMode = mode;
    notifyListeners();
  }

  Future<bool> updateBackendUrl(String? url) async {
    _api.setCustomBaseUrl(url);
    return await syncFromBackend();
  }

  // --- Backend Sync ---
  Future<bool> syncFromBackend() async {
    _isSyncing = true;
    notifyListeners();

    final online = await _api.checkBackendHealth();
    _isBackendOnline = online;
    if (!online) {
      _lastSyncError = _api.lastError ?? 'Server backend tidak terjangkau';
      _isSyncing = false;
      notifyListeners();
      return false;
    }

    try {
      final results = await Future.wait([
        _api.fetchBooks(),
        _api.fetchLoans(),
        _api.fetchPayments(),
        _api.fetchAccessCodes(),
        _api.fetchNotifications(userId: _currentUser.uid),
      ]);

      final booksRaw = results[0];
      if (booksRaw != null && booksRaw.isNotEmpty) {
        _books = booksRaw.map(BookModel.fromJson).toList();
      }
      final loansRaw = results[1];
      if (loansRaw != null) {
        _loans = loansRaw.map(LoanModel.fromJson).toList();
      }
      final paymentsRaw = results[2];
      if (paymentsRaw != null) {
        _payments = paymentsRaw.map(PaymentModel.fromJson).toList();
      }
      final codesRaw = results[3];
      if (codesRaw != null) {
        _accessCodes = codesRaw.map(AccessCodeModel.fromJson).toList();
      }
      final notifsRaw = results[4];
      if (notifsRaw != null) {
        final serverNotifs = notifsRaw.map(NotificationModel.fromJson).toList();
        _notifications.removeWhere((n) => n.userId == _currentUser.uid);
        _notifications.insertAll(0, serverNotifs);
      }

      _lastSyncError = null;
      _isSyncing = false;
      notifyListeners();
      return true;
    } catch (e) {
      _lastSyncError = 'Gagal sinkronisasi data: $e';
      _isSyncing = false;
      notifyListeners();
      return false;
    }
  }
}
