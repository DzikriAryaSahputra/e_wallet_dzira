import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/transaction_model.dart';
import '../providers/wallet_provider.dart';
import '../utils/app_colors.dart';

class TransactionDetailScreen extends StatefulWidget {
  final TransactionModel transaction;

  const TransactionDetailScreen({super.key, required this.transaction});

  @override
  State<TransactionDetailScreen> createState() => _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  late TextEditingController _titleController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.transaction.title);
  }

  // Fungsi Hapus
  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Hapus Transaksi?"),
        content: const Text("Saldo Anda akan berubah sesuai transaksi yang dihapus."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
          TextButton(
            onPressed: () {
              // Panggil Provider Delete
              Provider.of<WalletProvider>(context, listen: false)
                  .deleteTransaction(widget.transaction.id!);
              
              Navigator.pop(ctx); // Tutup Dialog
              Navigator.pop(context); // Kembali ke Dashboard
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Transaksi berhasil dihapus"), backgroundColor: Colors.red),
              );
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // Fungsi Edit
  void _showEditDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Edit Catatan"),
        content: TextField(
          controller: _titleController,
          decoration: const InputDecoration(hintText: "Nama transaksi baru"),
          maxLines: 3, // Izinkan input beberapa baris di dialog edit
          minLines: 1,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
          ElevatedButton(
            onPressed: () {
              if (_titleController.text.isNotEmpty) {
                // Panggil Provider Update
                Provider.of<WalletProvider>(context, listen: false)
                    .updateTransactionTitle(widget.transaction.id!, _titleController.text);
                
                Navigator.pop(ctx); // Tutup dialog
                setState(() {}); // Refresh tampilan halaman ini agar judul berubah
                
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Data berhasil diupdate!"), backgroundColor: Colors.green),
                );
              }
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    
    bool isExpense = widget.transaction.type == 'transfer' || widget.transaction.type == 'buy_gold';

    return Scaffold(
      appBar: AppBar(
        title: Text("Detail Transaksi", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: theme.iconTheme.color),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: _confirmDelete,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          children: [
            // ICON BESAR
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.cardColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isExpense ? Icons.arrow_upward : Icons.arrow_downward,
                size: 50,
                color: isExpense ? Colors.red : Colors.green,
              ),
            ),
            const SizedBox(height: 20),
            
            // --- BAGIAN YANG DIPERBAIKI (JUDUL) ---
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Gunakan Flexible agar teks mau mengalah jika ruang sempit
                Flexible(
                  child: Text(
                    _titleController.text,
                    style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center, // Teks rata tengah
                    overflow: TextOverflow.ellipsis, // Jika kepanjangan, ganti jadi "..."
                    maxLines: 3, // Maksimal 3 baris sebelum dipotong
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, size: 18, color: Colors.grey),
                  onPressed: _showEditDialog,
                )
              ],
            ),
            // ------------------------------------
            
            // NOMINAL
            Text(
              "${isExpense ? '-' : '+'} ${currencyFormatter.format(widget.transaction.amount)}",
              style: GoogleFonts.poppins(
                fontSize: 32, 
                fontWeight: FontWeight.bold,
                color: isExpense ? Colors.red : Colors.green
              ),
            ),
            
            const SizedBox(height: 40),
            
            // DETAIL KOTAK
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  _buildRow("Tipe Transaksi", widget.transaction.type.toUpperCase()),
                  const Divider(),
                  _buildRow("Tanggal", widget.transaction.date.substring(0, 16)), // Ambil YYYY-MM-DD HH:mm
                  const Divider(),
                  _buildRow("Status", "Berhasil", color: Colors.green),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.poppins(color: Colors.grey)),
          Text(
            value, 
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              color: color ?? Theme.of(context).textTheme.bodyMedium?.color
            )
          ),
        ],
      ),
    );
  }
}