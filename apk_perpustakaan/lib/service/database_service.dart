import 'package:sqflite/sqflite.dart';
import '../model/user.dart';
import '../model/buku.dart';
import '../model/peminjaman.dart';
import '../constants.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

class DatabaseService {
  static Database? _db;

  // ================= DATABASE INSTANCE =================
  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  // ================= INIT DATABASE =================
  static Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      '$dbPath/${AppConstants.dbName}',
      version: AppConstants.dbVersion,
      onCreate: (db, version) async {
        // ===== TABLE USERS =====
        await db.execute('''
          CREATE TABLE ${AppConstants.tableUsers}(
            ${AppConstants.colUserId} INTEGER PRIMARY KEY AUTOINCREMENT,
            ${AppConstants.colUserNama} TEXT,
            ${AppConstants.colUserEmail} TEXT UNIQUE,
            ${AppConstants.colUserPassword} TEXT,
            ${AppConstants.colUserRole} TEXT
          )
        ''');

        // ===== TABLE BUKU =====
        await db.execute('''
          CREATE TABLE ${AppConstants.tableBuku}(
            ${AppConstants.colBukuId} INTEGER PRIMARY KEY AUTOINCREMENT,
            ${AppConstants.colBukuJudul} TEXT,
            ${AppConstants.colBukuPenulis} TEXT,
            ${AppConstants.colBukuStok} INTEGER
          )
        ''');

        // ===== TABLE PEMINJAMAN =====
        await db.execute('''
          CREATE TABLE ${AppConstants.tablePeminjaman}(
            ${AppConstants.colPeminjamanId} INTEGER PRIMARY KEY AUTOINCREMENT,
            ${AppConstants.colPeminjamanUserId} INTEGER,
            ${AppConstants.colPeminjamanBookId} INTEGER,
            ${AppConstants.colPeminjamanTanggalPinjam} TEXT,
            ${AppConstants.colPeminjamanTanggalKembali} TEXT,
            ${AppConstants.colPeminjamanStatus} TEXT
          )
        ''');
      },
    );
  }

  // ================= HASH PASSWORD =================
  static String hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  // ================= USER =================
  static Future<User?> register({
    required String nama,
    required String email,
    required String password,
    String role = AppConstants.roleUser,
  }) async {
    final db = await database;

    final exists = await db.query(
      AppConstants.tableUsers,
      where: '${AppConstants.colUserEmail} = ?',
      whereArgs: [email],
    );
    if (exists.isNotEmpty) return null;

    final id = await db.insert(AppConstants.tableUsers, {
      AppConstants.colUserNama: nama,
      AppConstants.colUserEmail: email,
      AppConstants.colUserPassword: hashPassword(password),
      AppConstants.colUserRole: role,
    });

    return User(
      id: id,
      nama: nama,
      email: email,
      password: password,
      role: role,
    );
  }

  static Future<User?> login(String email, String password) async {
    final db = await database;
    final hashed = hashPassword(password);

    // Cek login biasa
    final result = await db.query(
      AppConstants.tableUsers,
      where:
          '${AppConstants.colUserEmail} = ? AND ${AppConstants.colUserPassword} = ?',
      whereArgs: [email, hashed],
    );

    if (result.isNotEmpty) {
      return User.fromMap(result.first);
    }

    // Jika gagal, cek login admin default
    final adminResult = await db.query(
      AppConstants.tableUsers,
      where: '${AppConstants.colUserRole} = ?',
      whereArgs: [AppConstants.roleAdmin],
    );

    if (adminResult.isNotEmpty &&
        email == adminResult.first[AppConstants.colUserEmail] &&
        hashed == adminResult.first[AppConstants.colUserPassword]) {
      return User.fromMap(adminResult.first);
    }

    return null;
  }

  static Future<void> createAdminDefault() async {
    final db = await database;
    final exists = await db.query(
      AppConstants.tableUsers,
      where: '${AppConstants.colUserRole} = ?',
      whereArgs: [AppConstants.roleAdmin],
    );
    if (exists.isEmpty) {
      await db.insert(AppConstants.tableUsers, {
        AppConstants.colUserNama: 'Admin',
        AppConstants.colUserEmail: 'admin@perpustika.com',
        AppConstants.colUserPassword: hashPassword('admin123'),
        AppConstants.colUserRole: AppConstants.roleAdmin,
      });
    }
  }

  static Future<void> createDefaultUser() async {
    final db = await database;
    final exists = await db.query(
      AppConstants.tableUsers,
      where: '${AppConstants.colUserRole} = ?',
      whereArgs: [AppConstants.roleUser],
    );
    if (exists.isEmpty) {
      await db.insert(AppConstants.tableUsers, {
        AppConstants.colUserNama: 'Mahasiswa',
        AppConstants.colUserEmail: 'user@perpustika.com',
        AppConstants.colUserPassword: hashPassword('user123'),
        AppConstants.colUserRole: AppConstants.roleUser,
      });
    }
  }

  static Future<User?> getUserById(int id) async {
    final db = await database;
    final result = await db.query(
      AppConstants.tableUsers,
      where: '${AppConstants.colUserId} = ?',
      whereArgs: [id],
    );
    if (result.isEmpty) return null;
    return User.fromMap(result.first);
  }

  // ================= BUKU =================
  static Future<int> addBuku(Buku buku) async {
    final db = await database;
    return db.insert(AppConstants.tableBuku, buku.toMap());
  }

  static Future<List<Buku>> getAllBuku() async {
    final db = await database;
    final data = await db.query(AppConstants.tableBuku);
    return data.map((e) => Buku.fromMap(e)).toList();
  }

  static Future<Buku?> getBukuById(int id) async {
    final db = await database;
    final data = await db.query(
      AppConstants.tableBuku,
      where: '${AppConstants.colBukuId} = ?',
      whereArgs: [id],
    );
    if (data.isEmpty) return null;
    return Buku.fromMap(data.first);
  }

  static Future<int> updateBuku(Buku buku) async {
    final db = await database;
    return db.update(
      AppConstants.tableBuku,
      buku.toMap(),
      where: '${AppConstants.colBukuId} = ?',
      whereArgs: [buku.id],
    );
  }

  static Future<int> deleteBuku(int id) async {
    final db = await database;
    return db.delete(
      AppConstants.tableBuku,
      where: '${AppConstants.colBukuId} = ?',
      whereArgs: [id],
    );
  }

  // ================= PEMINJAMAN =================
  static Future<int> addPeminjaman(Peminjaman p) async {
    final db = await database;
    return db.insert(AppConstants.tablePeminjaman, p.toMap());
  }

  static Future<List<Peminjaman>> getAllPeminjaman() async {
    final db = await database;
    final data = await db.query(AppConstants.tablePeminjaman);
    return data.map((e) => Peminjaman.fromMap(e)).toList();
  }

  static Future<int> updatePeminjaman(Peminjaman p) async {
    final db = await database;
    return db.update(
      AppConstants.tablePeminjaman,
      p.toMap(),
      where: '${AppConstants.colPeminjamanId} = ?',
      whereArgs: [p.id],
    );
  }

  static Future<int> deletePeminjaman(int id) async {
    final db = await database;
    return db.delete(
      AppConstants.tablePeminjaman,
      where: '${AppConstants.colPeminjamanId} = ?',
      whereArgs: [id],
    );
  }

  // ================= ACC PENGEMBALIAN =================
  static Future<int> accPengembalian(int peminjamanId) async {
    final db = await database;
    return db.update(
      AppConstants.tablePeminjaman,
      {
        AppConstants.colPeminjamanStatus: AppConstants.statusDikembalikan,
        AppConstants.colPeminjamanTanggalKembali:
            DateTime.now().toIso8601String(),
      },
      where: '${AppConstants.colPeminjamanId} = ?',
      whereArgs: [peminjamanId],
    );
  }
}
