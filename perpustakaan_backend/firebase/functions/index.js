/**
 * Cloud Functions for Firebase - Aplikasi Perpustakaan Digital
 * Mengimplementasikan aturan bisnis transaksi peminjaman, stok atomik,
 * verifikasi pembayaran, dan penerbitan kode akses unik.
 */

const functions = require("firebase-functions");
const admin = require("firebase-admin");
const crypto = require("crypto");

admin.initializeApp();
const db = admin.firestore();

/**
 * 1. Cloud Function: createLoanRequest
 * Memvalidasi stok eksemplar buku secara atomik dalam transaksi Firestore.
 */
exports.createLoanRequest = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError("unauthenticated", "Harus login terlebih dahulu.");
  }

  const { bookId, durationDays, paymentMethod } = data;
  const userId = context.auth.uid;
  const userRecord = await db.collection("users").doc(userId).get();
  const userName = userRecord.exists ? userRecord.data().name : "Anggota";

  return db.runTransaction(async (transaction) => {
    const bookRef = db.collection("books").doc(bookId);
    const bookDoc = await transaction.get(bookRef);

    if (!bookDoc.exists) {
      throw new functions.https.HttpsError("not-found", "Buku tidak ditemukan.");
    }

    const book = bookDoc.data();
    if (!book.isActive || book.availableCopies <= 0) {
      throw new functions.https.HttpsError("failed-precondition", "Eksemplar buku sedang habis.");
    }

    // Kurangi stok eksemplar secara atomik
    transaction.update(bookRef, {
      availableCopies: book.availableCopies - 1,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    const now = admin.firestore.Timestamp.now();
    const loanRef = db.collection("loans").doc();
    const paymentRef = db.collection("payments").doc();

    const dueAtDate = new Date();
    dueAtDate.setDate(dueAtDate.getDate() + parseInt(durationDays || 7));

    const newLoan = {
      loanId: loanRef.id,
      userId,
      userName,
      bookId,
      bookTitle: book.title,
      bookAuthor: book.author,
      bookCoverUrl: book.coverUrl,
      durationDays: parseInt(durationDays || 7),
      requestedAt: now,
      dueAt: admin.firestore.Timestamp.fromDate(dueAtDate),
      status: "requested",
      paymentId: paymentRef.id,
    };

    const newPayment = {
      paymentId: paymentRef.id,
      loanId: loanRef.id,
      userId,
      userName,
      amount: book.loanFee || 5000,
      adminFee: 1000,
      method: paymentMethod || "qris",
      status: "pending_verification",
      createdAt: now,
      referenceCode: `TRX-${Date.now().toString().slice(-6)}`,
    };

    transaction.set(loanRef, newLoan);
    transaction.set(paymentRef, newPayment);

    return { success: true, loanId: loanRef.id, paymentId: paymentRef.id };
  });
});

/**
 * 2. Cloud Function: verifyPaymentAndIssueCode
 * Khusus Petugas / Admin: Memverifikasi pembayaran dan menerbitkan kode akses acak unik (FR-08, FR-10).
 */
exports.verifyPaymentAndIssueCode = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError("unauthenticated", "Otorisasi diperlukan.");
  }

  const { paymentId, isApproved, note } = data;
  const staffId = context.auth.uid;
  const staffDoc = await db.collection("users").doc(staffId).get();
  const staffName = staffDoc.exists ? staffDoc.data().name : "Petugas Perpustakaan";

  return db.runTransaction(async (transaction) => {
    const paymentRef = db.collection("payments").doc(paymentId);
    const paymentDoc = await transaction.get(paymentRef);

    if (!paymentDoc.exists) {
      throw new functions.https.HttpsError("not-found", "Data pembayaran tidak ditemukan.");
    }

    const payment = paymentDoc.data();
    const loanRef = db.collection("loans").doc(payment.loanId);
    const now = admin.firestore.Timestamp.now();

    if (isApproved) {
      // Generate Kode Akses Acak Unik (contoh format: LIB-8924-XQ)
      const randomPart = Math.floor(1000 + Math.random() * 9000);
      const chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
      const suffix = chars[Math.floor(Math.random() * chars.length)] + chars[Math.floor(Math.random() * chars.length)];
      const rawCode = `LIB-${randomPart}-${suffix}`;

      const codeRef = db.collection("accessCodes").doc();
      const expiresDate = new Date();
      expiresDate.setHours(expiresDate.getHours() + 48); // Berlaku 48 jam

      const accessCodeData = {
        codeId: codeRef.id,
        loanId: payment.loanId,
        userId: payment.userId,
        code: rawCode,
        codeHash: crypto.createHash("sha256").update(rawCode).digest("hex"),
        issuedAt: now,
        expiresAt: admin.firestore.Timestamp.fromDate(expiresDate),
        status: "active",
        qrPayload: `https://perpustakaan.id/validate?code=${rawCode}&loan=${payment.loanId}`,
      };

      transaction.set(codeRef, accessCodeData);

      transaction.update(paymentRef, {
        status: "paid",
        verifiedBy: staffName,
        verifiedAt: now,
        proofNote: note || "Pembayaran disetujui & diverifikasi.",
      });

      transaction.update(loanRef, {
        status: "ready_for_pickup",
        approvedAt: now,
        approvedBy: staffName,
        accessCodeId: codeRef.id,
      });

      // Audit Log
      const auditRef = db.collection("auditLogs").doc();
      transaction.set(auditRef, {
        actorId: staffId,
        action: "PAYMENT_APPROVED_CODE_ISSUED",
        targetType: "loan",
        targetId: payment.loanId,
        createdAt: now,
        metadata: { code: rawCode },
      });

      return { success: true, message: "Lunas & Kode Akses Terbit", accessCode: rawCode };
    } else {
      transaction.update(paymentRef, {
        status: "rejected",
        verifiedBy: staffName,
        verifiedAt: now,
        proofNote: note || "Pembayaran tidak valid.",
      });

      transaction.update(loanRef, {
        status: "rejected",
        rejectionReason: note || "Pembayaran ditolak.",
      });

      return { success: true, message: "Pembayaran Ditolak" };
    }
  });
});

/**
 * 3. Cloud Function: validatePickupCode
 * Petugas meja layanan memvalidasi kode tiket saat penyerahan buku fisik.
 */
exports.validatePickupCode = functions.https.onCall(async (data, context) => {
  const { code } = data;
  const normalized = (code || "").trim().toUpperCase();

  const codeSnapshot = await db.collection("accessCodes").where("code", "==", normalized).limit(1).get();
  if (codeSnapshot.empty) {
    throw new functions.https.HttpsError("not-found", "Kode tiket tidak ditemukan.");
  }

  const codeDoc = codeSnapshot.docs[0];
  const codeData = codeDoc.data();

  if (codeData.status !== "active") {
    throw new functions.https.HttpsError("failed-precondition", `Kode sudah ${codeData.status}.`);
  }

  const now = admin.firestore.Timestamp.now();
  if (codeData.expiresAt.toMillis() < now.toMillis()) {
    await codeDoc.ref.update({ status: "expired" });
    throw new functions.https.HttpsError("deadline-exceeded", "Masa berlaku tiket telah kedaluwarsa.");
  }

  await codeDoc.ref.update({
    status: "used",
    usedAt: now,
  });

  const loanRef = db.collection("loans").doc(codeData.loanId);
  await loanRef.update({
    status: "borrowed",
    borrowedAt: now,
  });

  return { success: true, message: "Kode Valid! Buku diserahkan kepada peminjam." };
});

/**
 * 4. Cloud Function: returnBook
 * Mencatat pengembalian buku fisik dan memulihkan stok eksemplar di rak secara atomik.
 */
exports.returnBook = functions.https.onCall(async (data, context) => {
  const { loanId } = data;

  return db.runTransaction(async (transaction) => {
    const loanRef = db.collection("loans").doc(loanId);
    const loanDoc = await transaction.get(loanRef);

    if (!loanDoc.exists) {
      throw new functions.https.HttpsError("not-found", "Peminjaman tidak ditemukan.");
    }

    const loan = loanDoc.data();
    const now = admin.firestore.Timestamp.now();

    transaction.update(loanRef, {
      status: "returned",
      returnedAt: now,
    });

    const bookRef = db.collection("books").doc(loan.bookId);
    const bookDoc = await transaction.get(bookRef);

    if (bookDoc.exists) {
      const book = bookDoc.data();
      const updatedCopies = Math.min(book.totalCopies, (book.availableCopies || 0) + 1);
      transaction.update(bookRef, {
        availableCopies: updatedCopies,
      });
    }

    return { success: true, message: "Buku berhasil dikembalikan dan stok diperbarui." };
  });
});
