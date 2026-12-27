import 'package:flutter_test/flutter_test.dart';
import 'package:perpustakaan_digital/core/models/book_model.dart';
import 'package:perpustakaan_digital/core/models/loan_model.dart';
import 'package:perpustakaan_digital/core/models/payment_model.dart';
import 'package:perpustakaan_digital/core/services/app_state_provider.dart';

void main() {
  group('Aplikasi Perpustakaan Digital - Unit & Business Logic Tests', () {
    late AppStateProvider appState;

    setUp(() {
      appState = AppStateProvider(autoSync: false);
    });

    test('Initial books and categories are loaded properly', () {
      expect(appState.allBooks.isNotEmpty, true);
      expect(appState.totalBooksCount > 0, true);
      expect(appState.availableBooksCount > 0, true);
    });

    test('Book search filter works by title, author, and category', () {
      appState.setSearchQuery('Clean Code');
      expect(appState.filteredBooks.length, 1);
      expect(appState.filteredBooks.first.author.contains('Uncle Bob'), true);

      appState.setSearchQuery('');
      appState.setSelectedCategory('Teknologi & Komputer');
      for (final book in appState.filteredBooks) {
        expect(book.category, 'Teknologi & Komputer');
      }
    });

    test('Only available filter filters out out-of-stock books', () {
      appState.resetFilters();
      appState.toggleOnlyAvailable(true);
      for (final book in appState.filteredBooks) {
        expect(book.isAvailable, true);
        expect(book.availableCopies > 0, true);
      }
    });

    test('Loan creation decreases availableCopies atomically', () {
      final targetBook = appState.allBooks.firstWhere((b) => b.availableCopies > 0);
      final initialCopies = targetBook.availableCopies;

      appState.startBorrowWorkflow(targetBook);
      appState.setLoanDuration(14);
      final newLoan = appState.submitLoanRequest();

      expect(newLoan.status, LoanStatus.requested);
      expect(newLoan.durationDays, 14);

      // Verify book stock decreased by 1
      final updatedBook = appState.allBooks.firstWhere((b) => b.id == targetBook.id);
      expect(updatedBook.availableCopies, initialCopies - 1);
    });

    test('Access Code is NOT issued when payment is pending or unpaid (PRD Rule FR-08)', () {
      final targetBook = appState.allBooks.firstWhere((b) => b.availableCopies > 0);
      appState.startBorrowWorkflow(targetBook);
      final newLoan = appState.submitLoanRequest();

      // Submit payment proof -> status becomes pending_verification
      appState.submitPaymentProof(newLoan.paymentId!);
      final payment = appState.getPaymentByLoanId(newLoan.loanId);
      expect(payment?.status, PaymentStatus.pending_verification);

      // Verify no access code has been issued yet!
      final accessCode = appState.getAccessCodeByLoanId(newLoan.loanId);
      expect(accessCode == null, true);
    });

    test('Access Code is ONLY issued after Admin verifies payment as paid (PRD Rule FR-08, FR-10)', () {
      final targetBook = appState.allBooks.firstWhere((b) => b.availableCopies > 0);
      appState.startBorrowWorkflow(targetBook);
      final newLoan = appState.submitLoanRequest();

      // Admin verifies payment
      appState.verifyPayment(newLoan.paymentId!, isApproved: true, note: 'Lunas valid');

      final payment = appState.getPaymentByLoanId(newLoan.loanId);
      expect(payment?.status, PaymentStatus.paid);

      // Now access code MUST exist and be active!
      final accessCode = appState.getAccessCodeByLoanId(newLoan.loanId);
      expect(accessCode != null, true);
      expect(accessCode!.status.name, 'active');
      expect(accessCode.code.startsWith('LIB-'), true);

      // Loan status must now be ready_for_pickup
      final updatedLoan = appState.getLoanById(newLoan.loanId);
      expect(updatedLoan?.status, LoanStatus.ready_for_pickup);
    });

    test('Validation of Access Code handovers book and transitions loan to borrowed', () {
      final targetBook = appState.allBooks.firstWhere((b) => b.availableCopies > 0);
      appState.startBorrowWorkflow(targetBook);
      final newLoan = appState.submitLoanRequest();
      appState.verifyPayment(newLoan.paymentId!, isApproved: true);

      final accessCode = appState.getAccessCodeByLoanId(newLoan.loanId)!;
      final result = appState.validateAndHandoverBook(accessCode.code);
      expect(result, true);

      final updatedLoan = appState.getLoanById(newLoan.loanId);
      expect(updatedLoan?.status, LoanStatus.borrowed);
      expect(updatedLoan?.borrowedAt != null, true);
    });

    test('Returning book increases availableCopies back and updates status to returned', () {
      final targetBook = appState.allBooks.firstWhere((b) => b.availableCopies > 0);
      final originalStock = targetBook.availableCopies;

      appState.startBorrowWorkflow(targetBook);
      final newLoan = appState.submitLoanRequest();
      appState.verifyPayment(newLoan.paymentId!, isApproved: true);
      final accessCode = appState.getAccessCodeByLoanId(newLoan.loanId)!;
      appState.validateAndHandoverBook(accessCode.code);

      // Return the book
      appState.returnBook(newLoan.loanId);

      final finishedLoan = appState.getLoanById(newLoan.loanId);
      expect(finishedLoan?.status, LoanStatus.returned);
      expect(finishedLoan?.returnedAt != null, true);

      final restoredBook = appState.allBooks.firstWhere((b) => b.id == targetBook.id);
      expect(restoredBook.availableCopies, originalStock);
    });

    test('Admin CRUD and availability toggle work as expected', () {
      const testBook = BookModel(
        id: 'book-test-999',
        title: 'Arsitektur Flutter Modern',
        author: 'Tim Developer',
        publisher: 'Gramedia',
        year: 2026,
        isbn: '978-6020000000',
        category: 'Teknologi & Komputer',
        description: 'Buku panduan arsitektur aplikasi Flutter.',
        coverUrl: 'https://example.com/cover.jpg',
        totalCopies: 10,
        availableCopies: 10,
      );

      appState.addBook(testBook);
      expect(appState.allBooks.any((b) => b.id == 'book-test-999'), true);

      appState.toggleBookAvailability('book-test-999');
      expect(appState.allBooks.firstWhere((b) => b.id == 'book-test-999').isActive, false);

      appState.deleteBook('book-test-999');
      expect(appState.allBooks.any((b) => b.id == 'book-test-999'), false);
    });

    test('Dynamic User Authentication updates name, initial, and role automatically', () {
      // 1. Initial user is Dimas Pratama
      expect(appState.currentUser.name, 'Dimas Pratama');
      expect(appState.currentUser.name[0], 'D');

      // 2. Login as Budi Santoso with email
      appState.loginMember(email: 'budi.santoso@univ.ac.id');
      expect(appState.currentUser.name, 'Budi Santoso');
      expect(appState.currentUser.name[0], 'B');

      // 3. Login with brand new custom email and name
      appState.loginMember(
        email: 'alexander.graham@teknologi.id',
        name: 'Alexander Graham',
      );
      expect(appState.currentUser.name, 'Alexander Graham');
      expect(appState.currentUser.name[0], 'A');
      expect(appState.currentUser.memberNumber.startsWith('LIB-MBR-'), true);

      // 4. Auto-deriving name from email when name is empty
      appState.loginMember(email: 'siti_nurhaliza.safitri@domain.com');
      expect(appState.currentUser.name, 'Siti Nurhaliza Safitri');
      expect(appState.currentUser.name[0], 'S');

      // 5. Switching to Admin and back preserves the active member!
      appState.switchRole();
      expect(appState.isAdminMode, true);
      expect(appState.currentUser.name.contains('Sarah Wijaya'), true);

      appState.switchRole();
      expect(appState.isAdminMode, false);
      expect(appState.currentUser.name, 'Siti Nurhaliza Safitri');
    });
  });
}
