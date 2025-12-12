class TransactionModel {
  final int? id;
  final String title;
  final String type; // 'topup', 'buy_gold', 'sell_gold'
  final double amount; // Nominal Rupiah atau Gram Emas
  final String date;

  TransactionModel({
    this.id,
    required this.title,
    required this.type,
    required this.amount,
    required this.date,
  });

  // Mengubah data ke format Map untuk disimpan di SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'type': type,
      'amount': amount,
      'date': date,
    };
  }

  // Mengubah data dari Map SQLite kembali ke objek
  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'],
      title: map['title'],
      type: map['type'],
      amount: map['amount'],
      date: map['date'],
    );
  }
}