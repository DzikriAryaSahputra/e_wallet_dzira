import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../services/db_helper.dart';
import '../services/api_service.dart';

class WalletProvider with ChangeNotifier {
  // --- STATE (Data yang berubah-ubah) ---
  double _balance = 0;
  double _goldBalance = 0; // Dalam gram
  List<TransactionModel> _transactions = [];
  bool _isLoading = false;

  // --- GETTER (Agar UI bisa membaca data) ---
  double get balance => _balance;
  double get goldBalance => _goldBalance;
  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;

  // --- SERVICES ---
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final ApiService _apiService = ApiService();

  // 1. LOAD DATA (Dijalankan saat aplikasi dibuka)
  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    // Ambil semua transaksi dari SQLite
    _transactions = await _dbHelper.getTransactions();
    
    // Hitung ulang saldo berdasarkan riwayat transaksi agar akurat
    _recalculateBalances();

    _isLoading = false;
    notifyListeners();
  }

  // Fungsi privat untuk menghitung total saldo dari riwayat
  void _recalculateBalances() {
    double tempBalance = 0;
    double tempGold = 0;

    for (var trx in _transactions) {
      if (trx.type == 'topup') {
        tempBalance += trx.amount;
      } else if (trx.type == 'transfer' || trx.type == 'expense') {
        tempBalance -= trx.amount;
      } else if (trx.type == 'buy_gold') {
        tempBalance -= trx.amount; // Rupiah berkurang
        
        // LOGIKA BARU: Kita ambil jumlah gram dari Judul Transaksi
        // Format judul: "Beli Emas 0.050g"
        try {
          // Ambil teks antara "Emas " dan "g"
          String gramString = trx.title.split('Emas ')[1].split('g')[0];
          tempGold += double.parse(gramString);
        } catch (e) {
          // Abaikan jika format salah
        }
      } else if (trx.type == 'sell_gold') {
        tempBalance += trx.amount; // Rupiah bertambah
        
        // Kurangi gram
        try {
          String gramString = trx.title.split('Emas ')[1].split('g')[0];
          tempGold -= double.parse(gramString);
        } catch (e) {
          // Abaikan
        }
      }
    }
    
    _balance = tempBalance;
    _goldBalance = tempGold; // Update state emas
  }

  // 2. FITUR TOP UP (Menambah Saldo)
  Future<void> topUp(double amount) async {
    final newTrx = TransactionModel(
      title: "Top Up Saldo",
      type: 'topup',
      amount: amount,
      date: DateTime.now().toString(), // Simpan format string
    );

    // Simpan ke SQLite
    await _dbHelper.insertTransaction(newTrx);
    
    // Update State Lokal (biar UI langsung berubah tanpa loading lama)
    _transactions.insert(0, newTrx); 
    _balance += amount;
    
    notifyListeners();
  }

  // 3. FITUR TRANSFER (Mengurangi Saldo)
  Future<bool> transfer(double amount, String note) async {
    if (_balance < amount) return false; // Saldo tidak cukup

    final newTrx = TransactionModel(
      title: "Transfer ke $note",
      type: 'transfer',
      amount: amount,
      date: DateTime.now().toString(),
    );

    await _dbHelper.insertTransaction(newTrx);
    _transactions.insert(0, newTrx);
    _balance -= amount;
    
    notifyListeners();
    return true;
  }

  // 4. BELI EMAS (Rupiah -> Gram)
  Future<bool> buyGold(double amountRupiah, double currentPricePerGram) async {
    if (_balance < amountRupiah) return false;

    // Hitung dapat berapa gram
    double goldGot = amountRupiah / currentPricePerGram;

    final newTrx = TransactionModel(
      title: "Beli Emas ${goldGot.toStringAsFixed(3)}g",
      type: 'buy_gold',
      amount: amountRupiah, // Yang dicatat rupiah yang keluar
      date: DateTime.now().toString(),
    );

    await _dbHelper.insertTransaction(newTrx);
    _transactions.insert(0, newTrx);
    
    _balance -= amountRupiah;
    _goldBalance += goldGot; // Tambah saldo emas
    
    notifyListeners();
    return true;
  }

  // 5. JUAL EMAS (Gram -> Rupiah)
  Future<bool> sellGold(double amountGram, double currentPricePerGram) async {
    if (_goldBalance < amountGram) return false;

    double rupiahGot = amountGram * currentPricePerGram;

    final newTrx = TransactionModel(
      title: "Jual Emas ${amountGram.toStringAsFixed(3)}g",
      type: 'sell_gold',
      amount: rupiahGot, // Yang dicatat rupiah yang masuk
      date: DateTime.now().toString(),
    );

    await _dbHelper.insertTransaction(newTrx);
    _transactions.insert(0, newTrx);
    
    _balance += rupiahGot;
    _goldBalance -= amountGram; // Kurangi saldo emas
    
    notifyListeners();
    return true;
  }

  // 6. AMBIL HARGA EMAS TERBARU (API)
  Future<double> fetchLiveGoldPrice() async {
    return await _apiService.getGoldPrice();
  }
  Future<void> deleteTransaction(int id) async {
    await _dbHelper.deleteTransaction(id);
    
    // Hapus dari list di memori
    _transactions.removeWhere((item) => item.id == id);
    
    // Hitung ulang saldo karena ada transaksi hilang
    _recalculateBalances();
    
    notifyListeners();
  }

  // 8. EDIT TRANSAKSI
  Future<void> updateTransactionTitle(int id, String newTitle) async {
    await _dbHelper.updateTransaction(id, newTitle);
    
    // Update di list memori
    int index = _transactions.indexWhere((item) => item.id == id);
    if (index != -1) {
      // Kita buat object baru dengan title baru (karena TransactionModel final)
      TransactionModel old = _transactions[index];
      _transactions[index] = TransactionModel(
        id: old.id,
        title: newTitle, // Ini yang berubah
        type: old.type,
        amount: old.amount,
        date: old.date,
      );
    }
    
    notifyListeners();
  }
  // 9. RESET DOMPET (Hapus Semua Data)
  Future<void> resetWallet() async {
    await _dbHelper.clearAllTransactions(); // Hapus di SQL
    _transactions.clear(); // Hapus di List Memori
    _balance = 0;
    _goldBalance = 0;
    notifyListeners();
  }
} // Tutup kurawal class WalletProvider

