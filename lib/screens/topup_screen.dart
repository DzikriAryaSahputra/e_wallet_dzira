import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/wallet_provider.dart';
import '../utils/app_colors.dart';

class TopUpScreen extends StatefulWidget {
  const TopUpScreen({super.key});

  @override
  State<TopUpScreen> createState() => _TopUpScreenState();
}

class _TopUpScreenState extends State<TopUpScreen> {
  final TextEditingController _amountController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Daftar nominal cepat (Quick Action)
  final List<double> _quickAmounts = [50000, 100000, 200000, 500000, 1000000, 2500000];

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  // Fungsi saat tombol Top Up ditekan
  void _submitTopUp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    double amount = double.parse(_amountController.text.replaceAll('.', ''));

    // Panggil Provider untuk simpan ke Database & Update Saldo
    await Provider.of<WalletProvider>(context, listen: false).topUp(amount);

    setState(() => _isLoading = false);

    if (mounted) {
      // Tampilkan notifikasi sukses (SnackBar) - Syarat UI Wajib
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Top Up Berhasil!"),
          backgroundColor: Colors.green,
        ),
      );
      
      // Kembali ke Dashboard
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text("Top Up Saldo", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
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
              Text(
                "Mau isi saldo berapa?",
                style: GoogleFonts.poppins(
                  fontSize: 16, 
                  color: theme.textTheme.bodySmall?.color
                ),
              ),
              const SizedBox(height: 15),

              // INPUT FIELD NOMINAL
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                style: GoogleFonts.poppins(
                  fontSize: 24, 
                  fontWeight: FontWeight.bold,
                  color: theme.textTheme.bodyMedium?.color
                ),
                decoration: InputDecoration(
                  prefixText: "Rp ",
                  prefixStyle: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primaryLight),
                  hintText: "0",
                  hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.5)),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3))),
                  focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: AppColors.primaryLight, width: 2)),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Masukkan nominal';
                  if (double.tryParse(value) == null || double.parse(value) <= 0) return 'Nominal tidak valid';
                  return null;
                },
              ),

              const SizedBox(height: 30),

              // PILIHAN NOMINAL CEPAT (GRID)
              Text("Nominal Cepat", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16)),
              const SizedBox(height: 15),
              
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 2.2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: _quickAmounts.length,
                itemBuilder: (context, index) {
                  return _buildAmountCard(_quickAmounts[index], theme, isDark);
                },
              ),

              const SizedBox(height: 40),

              // TOMBOL SUBMIT
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitTopUp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryLight,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 5,
                    shadowColor: AppColors.primaryLight.withValues(alpha: 0.4),
                  ),
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        "Konfirmasi Top Up",
                        style: GoogleFonts.poppins(
                          fontSize: 16, 
                          fontWeight: FontWeight.bold,
                          color: Colors.white
                        ),
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAmountCard(double amount, ThemeData theme, bool isDark) {
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: '', decimalDigits: 0);
    return InkWell(
      onTap: () {
        // Isi textfield saat kotak ditekan
        _amountController.text = amount.toStringAsFixed(0);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.2)),
        ),
        alignment: Alignment.center,
        child: Text(
          formatter.format(amount),
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w500,
            color: theme.textTheme.bodyMedium?.color
          ),
        ),
      ),
    );
  }
}