// lib/constants.dart
import 'package:flutter/material.dart';

class AppConstants {
  // ---------------------
  // Database
  // ---------------------
  static const String dbName = "perpustakaan.db";
  static const int dbVersion = 1;

  // ---------------------
  // Table Names
  // ---------------------
  static const String tableUsers = "users";
  static const String tableBuku = "buku";
  static const String tablePeminjaman = "peminjaman";

  // ---------------------
  // User Roles
  // ---------------------
  static const String roleAdmin = "admin";
  static const String roleUser = "user";

  // ---------------------
  // Status Peminjaman
  // ---------------------
  static const String statusMenungguAcc = 'menunggu_acc';
  static const String statusDikembalikan = 'dikembalikan';
  static const String statusDipinjam = 'dipinjam';

  // ---------------------
  // Colors / UI
  // ---------------------
  static const Color primaryColor = Color(0xFF8B0000); // Merah tua
  static const Color secondaryColor = Color(0xFFFF6347); // Merah muda
  static const Color successColor = Color(0xFF28A745);
  static const Color errorColor = Color(0xFFDC3545);
  static const Color warningColor = Color(0xFFFFC107);
  static const Color textColor = Color(0xFF212529);

  // ---------------------
  // Default Assets
  // ---------------------
  static const String defaultBookImage = "assets/images/book_placeholder.png";
  static const String defaultUserImage = "assets/images/user_placeholder.png";

  // ---------------------
  // Messages
  // ---------------------
  static const String msgError = "Terjadi kesalahan. Silakan coba lagi.";
  static const String msgSuccess = "Berhasil!";
  static const String msgLoginFailed = "Email atau password salah.";
  static const String msgFieldRequired = "Field ini wajib diisi.";

  // ---------------------
  // Format
  // ---------------------
  static const String dateFormat = "yyyy-MM-dd";
  static const String dateTimeFormat = "yyyy-MM-dd HH:mm:ss";

  // ---------------------
  // Column Names Users
  // ---------------------
  static const String colUserId = "id";
  static const String colUserNama = "nama";
  static const String colUserEmail = "email";
  static const String colUserPassword = "password";
  static const String colUserRole = "role";

  // ---------------------
  // Column Names Buku
  // ---------------------
  static const String colBukuId = "id";
  static const String colBukuJudul = "judul";
  static const String colBukuPenulis = "penulis";
  static const String colBukuStok = "stok";

  // ---------------------
  // Column Names Peminjaman
  // ---------------------
  static const String colPeminjamanId = "id";
  static const String colPeminjamanUserId = "userId";
  static const String colPeminjamanBookId = "bookId";
  static const String colPeminjamanTanggalPinjam = "tanggalPinjam";
  static const String colPeminjamanTanggalKembali = "tanggalKembali";
  static const String colPeminjamanStatus = "status";

  // ---------------------
  // UI Constants
  // ---------------------
  static const double defaultPadding = 16.0;
  static const double cardBorderRadius = 16.0;
  static const double buttonBorderRadius = 8.0;
}
