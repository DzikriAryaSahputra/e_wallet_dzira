import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/transaction_model.dart';

class WalletProvider with ChangeNotifier {
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'dzira_wallet.db');
    // Hapus database lama jika versi berubah (opsional, tapi aman untuk dev)
    // await deleteDatabase(path); 
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // 1. Tabel Transaksi
        await db.execute('''
          CREATE TABLE transactions(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            amount REAL,
            date TEXT,
            type TEXT
          )
        ''');
        
        // 2. Tabel Info Saldo (Agar tidak reset saat restart)
        await db.execute('''
          CREATE TABLE wallet_info(
            id INTEGER PRIMARY KEY,
            balance REAL,
            goldBalance REAL
          )
        ''');
        
        // 3. Isi Data Awal (Saldo 0)
        await db.insert('wallet_info', {'id': 1, 'balance': 0.0, 'goldBalance': 0.0});
      },
    );
  }

  // State Data
  double _balance = 0.0;
  double _goldBalance = 0.0;
  List<TransactionModel> _transactions = [];
  bool _isLoading = false;

  double get balance => _balance;
  double get goldBalance => _goldBalance;
  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;

  // --- LOGIC UTAMA ---

  // 1. Load Data (DENGAN PENGAMAN TRY-CATCH)
  Future<void> loadData() async {
    try {
      _isLoading = true;
      notifyListeners(); // Update UI jadi Loading...

      final db = await database;
      
      // Cek apakah tabel wallet_info ada isinya?
      final walletData = await db.query('wallet_info', where: 'id = ?', whereArgs: [1]);
      
      if (walletData.isNotEmpty) {
        _balance = walletData.first['balance'] as double;
        _goldBalance = walletData.first['goldBalance'] as double;
      } else {
        // Jika kosong (kasus langka), kita isi default
        _balance = 0.0;
        _goldBalance = 0.0;
        await db.insert('wallet_info', {'id': 1, 'balance': 0.0, 'goldBalance': 0.0});
      }

      // Ambil Transaksi
      final List<Map<String, dynamic>> maps = await db.query('transactions', orderBy: 'date DESC');
      
      _transactions = List.generate(maps.length, (i) {
        return TransactionModel(
          id: maps[i]['id'],
          title: maps[i]['title'],
          amount: maps[i]['amount'],
          date: maps[i]['date'],
          type: maps[i]['type'],
        );
      });

    } catch (e) {
      print("ERROR DATABASE: $e");
      // Jika error, set saldo 0 agar aplikasi tidak loading selamanya
      _balance = 0.0;
      _transactions = [];
    } finally {
      // BAGIAN PENTING: Apapun yang terjadi, matikan loading!
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update Saldo ke Database
  Future<void> _updateWalletInfo() async {
    final db = await database;
    await db.update(
      'wallet_info',
      {'balance': _balance, 'goldBalance': _goldBalance},
      where: 'id = ?',
      whereArgs: [1],
    );
    notifyListeners();
  }

  // 2. Top Up (Fix)
  Future<void> topUp(double amount) async {
    try {
      final db = await database;
      _balance += amount; 

      TransactionModel trx = TransactionModel(
        title: "Top Up Saldo",
        amount: amount,
        date: DateTime.now().toIso8601String(),
        type: "topup",
      );
      
      await db.insert('transactions', trx.toMap());
      await _updateWalletInfo(); 
      await loadData(); // Refresh UI
    } catch (e) {
      print("Gagal Topup: $e");
    }
  }

  // 3. Transfer
  Future<bool> transfer(double amount, String note) async {
    if (_balance < amount) return false;

    try {
      final db = await database;
      _balance -= amount;

      TransactionModel trx = TransactionModel(
        title: note,
        amount: amount,
        date: DateTime.now().toIso8601String(),
        type: "transfer",
      );

      await db.insert('transactions', trx.toMap());
      await _updateWalletInfo();
      await loadData();
      return true;
    } catch (e) {
      print("Gagal Transfer: $e");
      return false;
    }
  }

  // 4. Beli Emas
  Future<bool> buyGold(double rupiahAmount, double currentGoldPrice) async {
    if (_balance < rupiahAmount) return false;

    try {
      double gramGot = rupiahAmount / currentGoldPrice;
      final db = await database;
      _balance -= rupiahAmount; 
      _goldBalance += gramGot;  

      TransactionModel trx = TransactionModel(
        title: "Beli Emas (${gramGot.toStringAsFixed(3)} g)",
        amount: rupiahAmount,
        date: DateTime.now().toIso8601String(),
        type: "buy_gold",
      );

      await db.insert('transactions', trx.toMap());
      await _updateWalletInfo();
      await loadData();
      return true;
    } catch (e) {
      print("Gagal Beli Emas: $e");
      return false;
    }
  }

  // 5. Jual Emas
  Future<bool> sellGold(double gramAmount, double currentBuybackPrice) async {
    if (_goldBalance < gramAmount) return false;

    try {
      double rupiahGot = gramAmount * currentBuybackPrice;
      final db = await database;
      _goldBalance -= gramAmount; 
      _balance += rupiahGot;      

      TransactionModel trx = TransactionModel(
        title: "Jual Emas (${gramAmount.toStringAsFixed(3)} g)",
        amount: rupiahGot,
        date: DateTime.now().toIso8601String(),
        type: "sell_gold",
      );

      await db.insert('transactions', trx.toMap());
      await _updateWalletInfo();
      await loadData();
      return true;
    } catch (e) {
      print("Gagal Jual Emas: $e");
      return false;
    }
  }

  // 6. Update Judul
  Future<void> updateTransactionTitle(int id, String newTitle) async {
    final db = await database;
    await db.update('transactions', {'title': newTitle}, where: 'id = ?', whereArgs: [id]);
    await loadData();
  }

  // 7. Delete Transaction
  Future<void> deleteTransaction(int id) async {
    final db = await database;
    final data = await db.query('transactions', where: 'id = ?', whereArgs: [id]);
    
    if (data.isNotEmpty) {
      double amount = data.first['amount'] as double;
      String type = data.first['type'] as String;

      if (type == 'topup' || type == 'sell_gold') {
        _balance -= amount;
      } else if (type == 'transfer' || type == 'buy_gold') {
        _balance += amount;
      }
      await _updateWalletInfo();
    }
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
    await loadData();
  }

  // 8. Reset Data
  Future<void> resetWallet() async {
    final db = await database;
    await db.delete('transactions');
    _balance = 0.0;
    _goldBalance = 0.0;
    await _updateWalletInfo();
    await loadData();
  }
}