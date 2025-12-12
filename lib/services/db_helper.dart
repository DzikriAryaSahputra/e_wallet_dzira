import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/transaction_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'dzira_wallet.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Membuat tabel transaksi
    await db.execute('''
      CREATE TABLE transactions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        type TEXT,
        amount REAL,
        date TEXT
      )
    ''');
  }

  // --- CRUD METHODS ---

  // 1. CREATE: Tambah Transaksi Baru
  Future<int> insertTransaction(TransactionModel transaction) async {
    Database db = await database;
    return await db.insert('transactions', transaction.toMap());
  }

  // 2. READ: Ambil Semua Riwayat Transaksi
  Future<List<TransactionModel>> getTransactions() async {
    Database db = await database;
    // Urutkan dari yang terbaru (DESC)
    final List<Map<String, dynamic>> maps = await db.query(
      'transactions',
      orderBy: "id DESC", 
    );
    return List.generate(maps.length, (i) {
      return TransactionModel.fromMap(maps[i]);
    });
  }

  // 3. DELETE: Hapus Transaksi Berdasarkan ID
  Future<void> deleteTransaction(int id) async {
    Database db = await database;
    await db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  // 4. UPDATE: Edit data transaksi (Misal: edit judul/catatan)
  Future<int> updateTransaction(int id, String newTitle) async {
    Database db = await database;
    return await db.update(
      'transactions',
      {'title': newTitle}, // Kita hanya izinkan edit judul agar saldo tidak kacau
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  // 5. DELETE ALL: Hapus semua data (Reset Aplikasi)
  Future<void> clearAllTransactions() async {
    Database db = await database;
    await db.delete('transactions');
  }
} // Tutup kurawal class DatabaseHelper
