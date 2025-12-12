import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/wallet_provider.dart';
import '../utils/app_colors.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _numberController = TextEditingController();
  
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    _numberController.dispose();
    super.dispose();
  }

  void _submitTransfer() async {
    if (!_formKey.currentState!.validate()) return;

    final wallet = Provider.of<WalletProvider>(context, listen: false);
    double amount = double.parse(_amountController.text.replaceAll('.', ''));

    // 1. VALIDASI SALDO
    if (wallet.balance < amount) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Saldo tidak mencukupi!"), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);

    // 2. PROSES TRANSFER
    // Kita gabungkan Nama Tujuan & Catatan ke dalam judul transaksi
    String note = _noteController.text.isEmpty ? "Transfer" : _noteController.text;
    String dest = _numberController.text;
    String fullTitle = "Kirim ke $dest ($note)";

    // Panggil Provider (Logic Backend)
    // Note: Kita menggunakan fungsi 'transfer' yang sudah ada di WalletProvider
    // Jika belum ada, fungsi ini akan mengurangi saldo dan mencatat transaksi
    bool success = await wallet.transfer(amount, fullTitle);

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Transfer Berhasil!"), backgroundColor: Colors.green),
      );
      Navigator.pop(context); // Kembali ke Dashboard
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final wallet = Provider.of<WalletProvider>(context);
    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: Text("Kirim Uang", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: theme.iconTheme.color),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // INFO SALDO SAAT INI
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: AppColors.primaryLight.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Saldo Aktif:", style: GoogleFonts.poppins(color: theme.textTheme.bodySmall?.color)),
                    Text(
                      currencyFormatter.format(wallet.balance),
                      style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: AppColors.primaryLight),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),

              // INPUT NOMOR TUJUAN
              _buildInputLabel("Tujuan Transfer"),
              TextFormField(
                controller: _numberController,
                keyboardType: TextInputType.number,
                decoration: _inputDecoration("Nomor Rekening / HP", Icons.person_outline, theme, isDark),
                validator: (val) => val!.isEmpty ? "Masukkan nomor tujuan" : null,
              ),
              
              const SizedBox(height: 20),

              // INPUT NOMINAL
              _buildInputLabel("Nominal"),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: _inputDecoration("0", Icons.attach_money, theme, isDark).copyWith(prefixText: "Rp "),
                validator: (val) {
                  if (val == null || val.isEmpty) return "Masukkan nominal";
                  if (double.tryParse(val) == null || double.parse(val) <= 0) return "Nominal tidak valid";
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // INPUT CATATAN (OPSIONAL)
              _buildInputLabel("Catatan (Opsional)"),
              TextFormField(
                controller: _noteController,
                decoration: _inputDecoration("Contoh: Bayar Hutang", Icons.edit_note, theme, isDark),
              ),

              const SizedBox(height: 40),

              // TOMBOL KIRIM
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitTransfer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 5,
                  ),
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        "Kirim Sekarang",
                        style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(label, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon, ThemeData theme, bool isDark) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: Colors.grey),
      filled: true,
      fillColor: theme.cardColor,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.2)),
      ),
    );
  }
}