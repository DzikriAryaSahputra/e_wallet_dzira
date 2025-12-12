import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/wallet_provider.dart';
import '../models/transaction_model.dart';
import '../utils/app_colors.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final walletProvider = Provider.of<WalletProvider>(context);
    
    // Gabungkan notifikasi Promo (Dummy) + Notifikasi Transaksi (Real)
    // Kita ambil 3 transaksi terbaru saja untuk dijadikan notifikasi
    final recentTransactions = walletProvider.transactions.take(3).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text("Notifikasi", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: theme.iconTheme.color),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all, color: AppColors.primaryLight),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Semua notifikasi ditandai sudah dibaca")));
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bagian 1: Notifikasi Transaksi (Data Asli)
            if (recentTransactions.isNotEmpty) ...[
              _buildSectionTitle("Terbaru"),
              ...recentTransactions.map((trx) => _buildTransactionNotif(trx, theme)),
              const SizedBox(height: 20),
            ],

            // Bagian 2: Info Promo (Data Dummy)
            _buildSectionTitle("Info & Promo"),
            _buildPromoNotif(
              theme,
              title: "Cashback 50% Beli Emas!",
              desc: "Dapatkan cashback maksimal 50rb untuk pembelian emas pertama.",
              date: "Hari ini",
              icon: Icons.percent,
              color: Colors.orange,
            ),
            _buildPromoNotif(
              theme,
              title: "Keamanan Akun",
              desc: "Jangan berikan kode OTP kepada siapapun termasuk pihak DZIRA.",
              date: "Kemarin",
              icon: Icons.shield,
              color: Colors.blue,
            ),
            _buildPromoNotif(
              theme,
              title: "Update Aplikasi v1.0",
              desc: "Nikmati fitur baru investasi emas dengan grafik interaktif.",
              date: "2 hari lalu",
              icon: Icons.system_update,
              color: Colors.green,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15, left: 5),
      child: Text(
        title,
        style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey),
      ),
    );
  }

  // Widget untuk notifikasi dari Transaksi Asli
  Widget _buildTransactionNotif(TransactionModel trx, ThemeData theme) {
    DateTime date = DateTime.parse(trx.date);
    String time = DateFormat('HH:mm').format(date); // Ambil jam saja

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.grey.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 5))
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon Lonceng kecil
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryLight.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.notifications_active, color: AppColors.primaryLight, size: 20),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Transaksi Berhasil",
                  style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14, color: theme.textTheme.bodyMedium?.color),
                ),
                const SizedBox(height: 4),
                Text(
                  "Pembayaran '${trx.title}' telah berhasil dilakukan.",
                  style: GoogleFonts.poppins(fontSize: 12, color: theme.textTheme.bodySmall?.color),
                ),
                const SizedBox(height: 8),
                Text(
                  time,
                  style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget untuk Promo (Dummy)
  Widget _buildPromoNotif(ThemeData theme, {required String title, required String desc, required String date, required IconData icon, required Color color}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.grey.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 5))
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14, color: theme.textTheme.bodyMedium?.color),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: GoogleFonts.poppins(fontSize: 12, color: theme.textTheme.bodySmall?.color),
                ),
                const SizedBox(height: 8),
                Text(
                  date,
                  style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}