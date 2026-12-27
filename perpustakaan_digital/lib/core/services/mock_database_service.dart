import '../models/book_model.dart';
import '../models/loan_model.dart';
import '../models/notification_model.dart';
import '../models/payment_model.dart';
import '../models/access_code_model.dart';
import '../models/user_model.dart';

class MockDatabaseService {
  static List<String> get categories => [
        'Semua Kategori',
        'Teknologi & Komputer',
        'Sains & Matematika',
        'Sastra & Fiksi',
        'Bisnis & Keuangan',
        'Pengembangan Diri',
        'Sejarah & Budaya',
      ];

  static List<UserModel> get initialUsers => [
        UserModel(
          uid: 'user-001',
          name: 'Dimas Pratama',
          email: 'dimas.pratama@example.com',
          phone: '081234567890',
          role: UserRole.member,
          memberNumber: 'LIB-MBR-2026-081',
          avatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=250&q=80',
          createdAt: DateTime(2026, 1, 15),
          isActive: true,
        ),
        UserModel(
          uid: 'user-002',
          name: 'Budi Santoso',
          email: 'budi.santoso@univ.ac.id',
          phone: '081298765431',
          role: UserRole.member,
          memberNumber: 'LIB-MBR-2026-102',
          avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=250&q=80',
          createdAt: DateTime(2026, 2, 1),
          isActive: true,
        ),
        UserModel(
          uid: 'user-003',
          name: 'Siti Nurhaliza',
          email: 'siti.nurhaliza@sekolah.id',
          phone: '081377889900',
          role: UserRole.member,
          memberNumber: 'LIB-MBR-2026-215',
          avatarUrl: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=250&q=80',
          createdAt: DateTime(2026, 2, 10),
          isActive: true,
        ),
        UserModel(
          uid: 'user-004',
          name: 'Ahmad Fauzi',
          email: 'ahmad.fauzi@gmail.com',
          phone: '081122334455',
          role: UserRole.member,
          memberNumber: 'LIB-MBR-2026-340',
          avatarUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=250&q=80',
          createdAt: DateTime(2026, 2, 18),
          isActive: true,
        ),
        UserModel(
          uid: 'user-005',
          name: 'Rina Kartika',
          email: 'rina.kartika@instansi.go.id',
          phone: '081566778899',
          role: UserRole.member,
          memberNumber: 'LIB-MBR-2026-488',
          avatarUrl: 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=250&q=80',
          createdAt: DateTime(2026, 2, 20),
          isActive: true,
        ),
        UserModel(
          uid: 'admin-001',
          name: 'Sarah Wijaya, S.I.Pust.',
          email: 'admin.library@perpustakaan.id',
          phone: '081198765432',
          role: UserRole.admin,
          memberNumber: 'LIB-STF-2024-001',
          avatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=250&q=80',
          createdAt: DateTime(2024, 5, 10),
          isActive: true,
        ),
      ];

  static List<BookModel> get initialBooks => [
        const BookModel(
          id: 'book-001',
          title: 'Clean Code: Panduan Praktis Pengembangan Perangkat Lunak',
          author: 'Robert C. Martin (Uncle Bob)',
          publisher: 'Prentice Hall Tech',
          year: 2023,
          isbn: '978-0132350884',
          category: 'Teknologi & Komputer',
          description:
              'Buku legendaris yang membedah seni menulis kode yang rapi, mudah dipelihara, dan dapat diuji. Dilengkapi studi kasus nyata dari refactoring kode buruk menjadi karya arsitektur perangkat lunak yang elegan.',
          coverUrl:
              'https://images.unsplash.com/photo-1532012164546-f432f2e3777a?auto=format&fit=crop&w=600&q=80',
          totalCopies: 6,
          availableCopies: 4,
          isActive: true,
          rating: 4.9,
          pageCount: 464,
          loanFee: 5000,
          isEbook: true,
          ebookChapters: [
            EbookChapter(
              title: 'Bab 1: Kode yang Bersih (Clean Code)',
              content:
                  'Kode yang bersih tidak terjadi begitu saja. Ia membutuhkan disiplin, perhatian terhadap detail, dan rasa tanggung jawab terhadap pengembang berikutnya yang akan membaca kode kita.\n\nSalah satu prinsip utama dalam Clean Code adalah keterbacaan. Kode lebih sering dibaca daripada ditulis. Oleh karena itu, memilih nama variabel, fungsi, dan kelas yang bermakna adalah investasi jangka panjang yang sangat berharga.',
            ),
            EbookChapter(
              title: 'Bab 2: Penamaan yang Bermakna',
              content:
                  'Gunakan nama yang mengungkapkan niat (intention-revealing names). Jika sebuah variabel membutuhkan komentar untuk menjelaskan fungsinya, maka nama variabel tersebut belum cukup baik.\n\nHindari singkatan yang ambigu dan gunakan istilah dari domain masalah yang sama secara konsisten di seluruh basis kode.',
            ),
          ],
        ),
        const BookModel(
          id: 'book-002',
          title: 'Atomic Habits: Perubahan Kecil yang Memberikan Hasil Luar Biasa',
          author: 'James Clear',
          publisher: 'Gramedia Pustaka Utama',
          year: 2022,
          isbn: '978-6020633176',
          category: 'Pengembangan Diri',
          description:
              'Cara terbukti untuk membangun kebiasaan baik dan menghilangkan kebiasaan buruk. James Clear memaparkan strategi praktis berlandaskan biologi, psikologi, dan neurosains.',
          coverUrl:
              'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?auto=format&fit=crop&w=600&q=80',
          totalCopies: 8,
          availableCopies: 3,
          isActive: true,
          rating: 4.9,
          pageCount: 352,
          loanFee: 4000,
          isEbook: true,
          ebookChapters: [
            EbookChapter(
              title: 'Bab 1: Kekuatan Kebiasaan Kecil',
              content:
                  'Perubahan kecil yang dilakukan secara konsisten setiap hari menghasilkan dampak luar biasa dalam jangka panjang. Peningkatan 1% setiap hari akan menghasilkan pertumbuhan lebih dari 37 kali lipat dalam satu tahun.\n\nKebiasaan adalah bunga majemuk dari pengembangan diri.',
            ),
            EbookChapter(
              title: 'Bab 2: Empat Hukum Perubahan Perilaku',
              content:
                  'Setiap kebiasaan dibentuk melalui empat tahap: Petunjuk (Cue), Keinginan (Craving), Respons (Response), dan Imbalan (Reward).',
            ),
          ],
        ),
        const BookModel(
          id: 'book-003',
          title: 'Sapiens: Riwayat Singkat Umat Manusia',
          author: 'Yuval Noah Harari',
          publisher: 'KPG (Kepustakaan Populer Gramedia)',
          year: 2021,
          isbn: '978-6024244163',
          category: 'Sejarah & Budaya',
          description:
              'Penjelajahan komprehensif mengenai bagaimana spesies kera tak berarti bisa menjadi penguasa planet bumi melalui revolusi kognitif, pertanian, dan sains.',
          coverUrl:
              'https://images.unsplash.com/photo-1512820790803-83ca734da794?auto=format&fit=crop&w=600&q=80',
          totalCopies: 5,
          availableCopies: 0, // Out of stock example for availability testing!
          isActive: true,
          rating: 4.8,
          pageCount: 512,
          loanFee: 6000,
        ),
        const BookModel(
          id: 'book-004',
          title: 'Designing Data-Intensive Applications',
          author: 'Martin Kleppmann',
          publisher: "O'Reilly Media",
          year: 2024,
          isbn: '978-1449373320',
          category: 'Teknologi & Komputer',
          description:
              'Panduan mendalam mengenai arsitektur sistem terdistribusi, penyimpanan data terukur, konsistensi data, replikasi, dan partisi untuk aplikasi skala internet modern.',
          coverUrl:
              'https://images.unsplash.com/photo-1524995997946-a1c2e315a42f?auto=format&fit=crop&w=600&q=80',
          totalCopies: 4,
          availableCopies: 2,
          isActive: true,
          rating: 5.0,
          pageCount: 616,
          loanFee: 7500,
        ),
        const BookModel(
          id: 'book-005',
          title: 'The Psychology of Money',
          author: 'Morgan Housel',
          publisher: 'BACA Publishing',
          year: 2022,
          isbn: '978-6026486578',
          category: 'Bisnis & Keuangan',
          description:
              'Pelajaran abadi mengenai kekayaan, keserakahan, dan kebahagiaan. Menjelaskan bahwa kesuksesan finansial bukan hanya soal kepintaran matematika, tetapi bagaimana kita mengelola perilaku.',
          coverUrl:
              'https://images.unsplash.com/photo-1592496431122-2349e0fbc666?auto=format&fit=crop&w=600&q=80',
          totalCopies: 5,
          availableCopies: 2,
          isActive: true,
          rating: 4.7,
          pageCount: 268,
          loanFee: 5000,
        ),
        const BookModel(
          id: 'book-006',
          title: 'Laskar Pelangi (Edisi Kolektor)',
          author: 'Andrea Hirata',
          publisher: 'Bentang Pustaka',
          year: 2020,
          isbn: '978-9791227841',
          category: 'Sastra & Fiksi',
          description:
              'Kisah inspiratif sepuluh anak laskar pelangi di Belitung yang gigih memperjuangkan pendidikan di tengah keterbatasan fasilitas dan kemiskinan.',
          coverUrl:
              'https://images.unsplash.com/photo-1497633762265-9d179a990aa6?auto=format&fit=crop&w=600&q=80',
          totalCopies: 7,
          availableCopies: 5,
          isActive: true,
          rating: 4.9,
          pageCount: 529,
          loanFee: 3500,
        ),
        const BookModel(
          id: 'book-007',
          title: 'Cosmos: Penjelajahan Alam Semesta',
          author: 'Carl Sagan',
          publisher: 'Kepustakaan Populer Gramedia',
          year: 2023,
          isbn: '978-6024242220',
          category: 'Sains & Matematika',
          description:
              'Karya sains populer mahakarya yang menelusuri 15 miliar tahun evolusi kosmik dan perkembangan peradaban sains umat manusia di panggung alam semesta.',
          coverUrl:
              'https://images.unsplash.com/photo-1451187580459-43490279c0fa?auto=format&fit=crop&w=600&q=80',
          totalCopies: 3,
          availableCopies: 2,
          isActive: true,
          rating: 4.9,
          pageCount: 420,
          loanFee: 5000,
        ),
      ];

  static List<LoanModel> get initialLoans => [
        LoanModel(
          loanId: 'PJ-2026-0842',
          userId: 'user-001',
          userName: 'Dimas Pratama',
          bookId: 'book-001',
          bookTitle: 'Clean Code: Panduan Praktis Pengembangan Perangkat Lunak',
          bookAuthor: 'Robert C. Martin (Uncle Bob)',
          bookCoverUrl:
              'https://images.unsplash.com/photo-1532012164546-f432f2e3777a?auto=format&fit=crop&w=600&q=80',
          durationDays: 7,
          requestedAt: DateTime(2026, 11, 18, 14, 30),
          approvedAt: DateTime(2026, 11, 18, 15, 00),
          dueAt: DateTime(2026, 11, 25, 23, 59),
          status: LoanStatus.ready_for_pickup,
          approvedBy: 'Sarah Wijaya, S.I.Pust.',
          accessCodeId: 'AC-8924-XQ',
          paymentId: 'PAY-2026-001',
        ),
        LoanModel(
          loanId: 'PJ-2026-0799',
          userId: 'user-001',
          userName: 'Dimas Pratama',
          bookId: 'book-002',
          bookTitle: 'Atomic Habits: Perubahan Kecil yang Memberikan Hasil Luar Biasa',
          bookAuthor: 'James Clear',
          bookCoverUrl:
              'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?auto=format&fit=crop&w=600&q=80',
          durationDays: 14,
          requestedAt: DateTime(2026, 11, 20, 10, 15),
          status: LoanStatus.requested,
          paymentId: 'PAY-2026-002',
        ),
        LoanModel(
          loanId: 'PJ-2026-0610',
          userId: 'user-001',
          userName: 'Dimas Pratama',
          bookId: 'book-005',
          bookTitle: 'The Psychology of Money',
          bookAuthor: 'Morgan Housel',
          bookCoverUrl:
              'https://images.unsplash.com/photo-1592496431122-2349e0fbc666?auto=format&fit=crop&w=600&q=80',
          durationDays: 7,
          requestedAt: DateTime(2026, 10, 1, 9, 0),
          approvedAt: DateTime(2026, 10, 1, 10, 0),
          borrowedAt: DateTime(2026, 10, 1, 14, 0),
          dueAt: DateTime(2026, 10, 8, 23, 59),
          returnedAt: DateTime(2026, 10, 7, 16, 20),
          status: LoanStatus.returned,
          approvedBy: 'Sarah Wijaya, S.I.Pust.',
          accessCodeId: 'AC-5512-AB',
          paymentId: 'PAY-2026-003',
        ),
      ];

  static List<PaymentModel> get initialPayments => [
        PaymentModel(
          paymentId: 'PAY-2026-001',
          loanId: 'PJ-2026-0842',
          userId: 'user-001',
          userName: 'Dimas Pratama',
          amount: 5000,
          adminFee: 1000,
          method: PaymentMethod.qris,
          status: PaymentStatus.paid,
          proofUrl: 'https://images.unsplash.com/photo-1554224155-8d04cb21cd6c?auto=format&fit=crop&w=400&q=80',
          proofNote: 'Pembayaran QRIS via GoPay sukses',
          verifiedBy: 'Sarah Wijaya, S.I.Pust.',
          verifiedAt: DateTime(2026, 11, 18, 15, 05),
          createdAt: DateTime(2026, 11, 18, 14, 45),
          referenceCode: 'QRIS-GOPAY-99214',
        ),
        PaymentModel(
          paymentId: 'PAY-2026-002',
          loanId: 'PJ-2026-0799',
          userId: 'user-001',
          userName: 'Dimas Pratama',
          amount: 4000,
          adminFee: 1000,
          method: PaymentMethod.bank_transfer,
          status: PaymentStatus.pending_verification,
          proofUrl: 'https://images.unsplash.com/photo-1554224155-8d04cb21cd6c?auto=format&fit=crop&w=400&q=80',
          proofNote: 'Transfer via BCA m-banking a.n Dimas Pratama',
          createdAt: DateTime(2026, 11, 20, 10, 25),
          referenceCode: 'BCA-TRF-38411',
        ),
      ];

  static List<AccessCodeModel> get initialAccessCodes => [
        AccessCodeModel(
          codeId: 'AC-8924-XQ',
          loanId: 'PJ-2026-0842',
          userId: 'user-001',
          code: 'LIB-8924-XQ',
          issuedAt: DateTime(2026, 11, 18, 15, 05),
          expiresAt: DateTime.now().add(const Duration(hours: 48)),
          status: AccessCodeStatus.active,
          qrPayload: 'https://perpustakaan.id/validate?code=LIB-8924-XQ&loan=PJ-2026-0842',
        ),
      ];

  static List<NotificationModel> get initialNotifications => [
        NotificationModel(
          id: 'notif-001',
          userId: 'user-001',
          title: 'Pembayaran Lunas & Kode Akses Terbit',
          message:
              'Pembayaran PAY-2026-001 untuk buku Clean Code telah diverifikasi. Kode Akses Anda: LIB-8924-XQ.',
          type: NotificationType.payment,
          loanId: 'PJ-2026-0842',
          isRead: false,
          createdAt: DateTime.now().subtract(const Duration(hours: 3)),
        ),
        NotificationModel(
          id: 'notif-002',
          userId: 'user-001',
          title: 'Pengingat Batas Pengambilan',
          message:
              'Segera ambil buku Clean Code di meja layanan perpustakaan sebelum masa berlaku kode akses berakhir.',
          type: NotificationType.reminder,
          loanId: 'PJ-2026-0842',
          isRead: false,
          createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        ),
      ];
}
