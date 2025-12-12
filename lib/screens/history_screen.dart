import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/wallet_provider.dart';
import '../models/transaction_model.dart';
import '../utils/app_colors.dart';
import 'transaction_detail_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final walletProvider = Provider.of<WalletProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text("Riwayat Transaksi", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        automaticallyImplyLeading: false, // Hilangkan tombol back default
      ),
      body: walletProvider.transactions.isEmpty
          ? Center(child: Text("Belum ada transaksi", style: GoogleFonts.poppins(color: Colors.grey)))
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: walletProvider.transactions.length,
              itemBuilder: (context, index) {
                final trx = walletProvider.transactions[index];
                return GestureDetector(
                  onTap: () {
                    // KE HALAMAN DETAIL (Update/Delete)
                    Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (_) => TransactionDetailScreen(transaction: trx))
                    );
                  },
                  child: _buildHistoryItem(trx, theme),
                );
              },
            ),
    );
  }

  Widget _buildHistoryItem(TransactionModel trx, ThemeData theme) {
    // Gunakan logika tampilan yang sama dengan dashboard tapi lebih simpel
    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    bool isExpense = trx.type == 'transfer' || trx.type == 'buy_gold';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(
            isExpense ? Icons.arrow_upward : Icons.arrow_downward,
            color: isExpense ? Colors.red : Colors.green,
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trx.title,
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: theme.textTheme.bodyMedium?.color),
                ),
                Text(
                  trx.date.substring(0, 10),
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          Text(
            "${isExpense ? '-' : '+'} ${currencyFormatter.format(trx.amount)}",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: isExpense ? (theme.brightness == Brightness.dark ? Colors.white : Colors.black) : Colors.green,
            ),
          ),
        ],
      ),
    );
  }
}