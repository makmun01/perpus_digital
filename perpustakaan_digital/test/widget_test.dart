import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perpustakaan_digital/core/models/loan_model.dart';
import 'package:perpustakaan_digital/core/models/payment_model.dart';
import 'package:perpustakaan_digital/core/services/app_state_provider.dart';
import 'package:perpustakaan_digital/features/member/presentation/ebook_reader_screen.dart';
import 'package:perpustakaan_digital/features/member/presentation/member_main_layout.dart';
import 'package:perpustakaan_digital/features/member/presentation/notifications_screen.dart';
import 'package:perpustakaan_digital/features/member/presentation/settings_screen.dart';
import 'package:perpustakaan_digital/main.dart';

void main() {
  testWidgets('App renders splash screen successfully', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PerpustakaanDigitalApp(autoSync: false));
    expect(find.text('Perpustakaan Digital'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 3));
  });

  group('Responsive UI & New Screens Widget Tests', () {
    testWidgets(
      'MemberMainLayout renders without overflow on small Android (360x640)',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

      final state = AppStateProvider(autoSync: false);
      await tester.pumpWidget(MaterialApp(home: MemberMainLayout(appState: state)));
      await tester.pump();
      expect(find.text('Beranda'), findsOneWidget);
      expect(find.byIcon(Icons.explore_outlined), findsOneWidget);
      expect(find.byIcon(Icons.bookmark_outline_rounded), findsOneWidget);
      expect(find.byIcon(Icons.person_outline_rounded), findsOneWidget);
    });

    testWidgets(
      'MemberMainLayout renders cleanly on standard Android (412x915) & switches tabs',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

      final state = AppStateProvider(autoSync: false);
      await tester.pumpWidget(MaterialApp(home: MemberMainLayout(appState: state)));
      await tester.pump();

        await tester.tap(find.byIcon(Icons.bookmark_outline_rounded));
        await tester.pump();
        expect(find.text('Pinjaman Saya'), findsOneWidget);
      },
    );

    testWidgets('NotificationsScreen, SettingsScreen, and EbookReaderScreen render properly', (WidgetTester tester) async {
      final state = AppStateProvider(autoSync: false);
      final ebook = state.allBooks.firstWhere((b) => b.isEbook);

        await tester.pumpWidget(
          MaterialApp(home: NotificationsScreen(appState: state)),
        );
        expect(find.text('Notifikasi'), findsOneWidget);

        await tester.pumpWidget(
          MaterialApp(home: SettingsScreen(appState: state)),
        );
        expect(find.text('Pengaturan Aplikasi'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('com.perpustakaandigital.mobile'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('com.perpustakaandigital.mobile'), findsOneWidget);

        await tester.pumpWidget(
          MaterialApp(
            home: EbookReaderScreen(book: ebook, appState: state),
          ),
        );
        expect(find.text(ebook.title), findsOneWidget);
      },
    );
  });

  group('AppStateProvider Business Rules & Security Validation', () {
    test('Search and category filter works accurately', () {
      final state = AppStateProvider(autoSync: false);
      expect(state.allBooks.isNotEmpty, true);

      state.setSearchQuery('Clean Code');
      expect(state.filteredBooks.any((b) => b.id == 'book-001'), true);

      state.resetFilters();
      state.toggleOnlyAvailable(true);
      expect(state.filteredBooks.every((b) => b.isAvailable), true);
    });

    test('Out-of-stock book cannot be borrowed (validation rule)', () {
      final state = AppStateProvider(autoSync: false);
      final outOfStockBook = state.allBooks.firstWhere((b) => !b.isAvailable);
      state.startBorrowWorkflow(outOfStockBook);
      expect(() => state.submitLoanRequest(), throwsStateError);
    });

    test('Borrow, payment verification, access code, ebook access, and return flow', () {
      final state = AppStateProvider(autoSync: false);
      final book = state.allBooks.firstWhere((b) => b.id == 'book-002');
      final initialStock = book.availableCopies;

      expect(state.canReadEbook(book), false);

      state.startBorrowWorkflow(book);
      state.setLoanDuration(7);
      state.setPaymentMethod(PaymentMethod.qris);
      final loan = state.submitLoanRequest();

      final updatedBook = state.allBooks.firstWhere((b) => b.id == 'book-002');
      expect(updatedBook.availableCopies, initialStock - 1);

      final payment = state.getPaymentByLoanId(loan.loanId)!;
      state.submitPaymentProof(payment.paymentId);
      state.verifyPayment(payment.paymentId, isApproved: true);

      final verifiedLoan = state.getLoanById(loan.loanId)!;
      expect(verifiedLoan.status, LoanStatus.ready_for_pickup);
      expect(state.canReadEbook(updatedBook), true);

      final accessCode = state.getAccessCodeByLoanId(loan.loanId)!;
      final handedOver = state.validateAndHandoverBook(accessCode.code);
      expect(handedOver, true);
      expect(state.getLoanById(loan.loanId)!.status, LoanStatus.borrowed);

      state.returnBook(loan.loanId);
      expect(state.getLoanById(loan.loanId)!.status, LoanStatus.returned);
      expect(
        state.allBooks.firstWhere((b) => b.id == 'book-002').availableCopies,
        initialStock,
      );
    });

    test('Notifications and E-Book reader settings work', () {
      final state = AppStateProvider(autoSync: false);
      expect(state.memberNotifications.isNotEmpty, true);
      final unreadBefore = state.unreadNotificationCount;
      expect(unreadBefore, greaterThan(0));

      state.markAllNotificationsRead();
      expect(state.unreadNotificationCount, 0);

      state.setEbookFontSize(20);
      expect(state.ebookFontSize, 20);
      state.setEbookThemeMode('sepia');
      expect(state.ebookThemeMode, 'sepia');
    });
  });
}
