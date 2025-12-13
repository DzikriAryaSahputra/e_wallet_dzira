import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/wallet_provider.dart';
import '../utils/app_colors.dart';
import '../services/api_service.dart'; // Import API Service

class GoldScreen extends StatefulWidget {
  const GoldScreen({super.key});

  @override
  State<GoldScreen> createState() => _GoldScreenState();
}

class _GoldScreenState extends State<GoldScreen> {
  // Variabel Harga (Tidak lagi final/hardcode, karena akan berubah sesuai API)
  double _buyPrice = 0; 
  double _sellPrice = 0;
  
  final TextEditingController _amountController = TextEditingController();
  final ApiService _apiService = ApiService(); // Instance API
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGoldPrice();
  }

  // --- FUNGSI AMBIL HARGA DARI API ---
  Future<void> _loadGoldPrice() async {
    setState(() => _isLoading = true);

    try {
      // Panggil fungsi API yang sudah kita update sebelumnya
      double price = await _apiService.getGoldPrice();
      
      setState(() {
        _buyPrice = price;
        // Simulasi Spread: Harga Jual (Buyback) biasanya lebih murah 4% dari harga beli
        _sellPrice = price * 0.96; 
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        // Jika error, fallback ke harga estimasi
        _buyPrice = 1500000;
        _sellPrice = 1440000;
        _isLoading = false;
      });
    }
  }

  // --- LOGIKA TRANSAKSI ---
  void _showTransactionDialog(bool isBuying) {
    // Cegah transaksi jika harga belum termuat (masih 0)
    if (_buyPrice == 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Tunggu harga emas termuat...")));
      return;
    }

    _amountController.clear();
    final wallet = Provider.of<WalletProvider>(context, listen: false);
    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isBuying ? "Beli Emas" : "Jual Emas",
                      style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    // Tampilkan harga acuan di dialog
                    Text(
                      "@ ${currencyFormatter.format(isBuying ? _buyPrice : _sellPrice)}/g",
                      style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  isBuying 
                    ? "Saldo Anda: ${currencyFormatter.format(wallet.balance)}"
                    : "Aset Emas Anda: ${wallet.goldBalance.toStringAsFixed(3)} gram",
                  style: GoogleFonts.poppins(color: Colors.grey),
                ),
                const SizedBox(height: 20),
                
                // Input Field
                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: isBuying ? "Nominal Rupiah" : "Jumlah Gram",
                    hintText: isBuying ? "Min. Rp 10.000" : "0.01",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    suffixText: isBuying ? "IDR" : "Gram",
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Tombol Konfirmasi
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isBuying ? Colors.green : Colors.red,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () async {
                      if (_amountController.text.isEmpty) return;
                      double val = double.parse(_amountController.text.replaceAll(',', '.'));
                      
                      Navigator.pop(context); // Tutup Dialog
                      
                      if (isBuying) {
                        await _processBuy(val);
                      } else {
                        await _processSell(val);
                      }
                    },
                    child: Text("Konfirmasi", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _processBuy(double rupiahAmount) async {
    final wallet = Provider.of<WalletProvider>(context, listen: false);
    if (wallet.balance < rupiahAmount) {
      _showError("Saldo Rupiah tidak cukup!");
      return;
    }
    // Gunakan _buyPrice yang didapat dari API
    bool success = await wallet.buyGold(rupiahAmount, _buyPrice);
    if (success) _showSuccess("Berhasil membeli emas!");
  }

  Future<void> _processSell(double gramAmount) async {
    final wallet = Provider.of<WalletProvider>(context, listen: false);
    if (wallet.goldBalance < gramAmount) {
      _showError("Saldo Emas tidak cukup!");
      return;
    }
    // Gunakan _sellPrice yang didapat dari API
    bool success = await wallet.sellGold(gramAmount, _sellPrice);
    if (success) _showSuccess("Berhasil menjual emas!");
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }
  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.green));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wallet = Provider.of<WalletProvider>(context);
    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    
    // Nilai aset user berdasarkan harga jual saat ini
    double goldValue = wallet.goldBalance * (_sellPrice == 0 ? _buyPrice : _sellPrice);

    return Scaffold(
      appBar: AppBar(
        title: Text("Investasi Emas", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: theme.iconTheme.color),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // Tombol Refresh Harga
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadGoldPrice,
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 1. GRAFIK HARGA (MENGGUNAKAN CUSTOM PAINTER)
            Container(
              height: 220,
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 5))
                ],
              ),
              child: Stack(
                children: [
                  // Latar Belakang Grafik
                  Positioned.fill(
                    child: CustomPaint(
                      painter: ChartBackgroundPainter(isDark: theme.brightness == Brightness.dark),
                    ),
                  ),
                  // Grafik Garis Emas
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: CustomPaint(
                        painter: GoldChartPainter(),
                      ),
                    ),
                  ),
                  // Teks Harga
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Harga Beli Saat Ini (Live)", style: GoogleFonts.poppins(color: Colors.grey, fontSize: 12)),
                      _isLoading 
                          ? Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Text("Memuat harga...", style: GoogleFonts.poppins(fontSize: 18, color: Colors.grey)),
                            )
                          : Text(
                              currencyFormatter.format(_buyPrice),
                              style: GoogleFonts.poppins(
                                color: Colors.amber, 
                                fontSize: 26, 
                                fontWeight: FontWeight.bold
                              ),
                            ),
                      if (!_isLoading)
                        Text(
                          "Buyback: ${currencyFormatter.format(_sellPrice)}",
                          style: GoogleFonts.poppins(color: Colors.green, fontSize: 12),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // 2. KARTU ASET SAYA
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFFD4AF37), Color(0xFFF7E17F)]),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.amber.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 5))],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Total Aset Emas", style: GoogleFonts.poppins(color: Colors.black54, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 5),
                      Text(
                        "${wallet.goldBalance.toStringAsFixed(3)} g",
                        style: GoogleFonts.poppins(color: Colors.black87, fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "≈ ${currencyFormatter.format(goldValue)}",
                        style: GoogleFonts.poppins(color: Colors.black54, fontSize: 14),
                      ),
                    ],
                  ),
                  const Icon(Icons.savings_outlined, size: 50, color: Colors.black12),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 3. TOMBOL AKSI
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _showTransactionDialog(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.arrow_downward, color: Colors.white),
                        Text("Beli Emas", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _showTransactionDialog(false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.arrow_upward, color: Colors.white),
                        Text("Jual Emas", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 30),
            
            // Info
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.grey),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Text(
                      "Harga emas diambil dari pasar dunia (GoldAPI) dan diupdate secara real-time saat halaman dibuka.",
                      style: GoogleFonts.poppins(fontSize: 12, color: theme.textTheme.bodySmall?.color),
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

// --- CLASS PAINTER UNTUK MENGGAMBAR GRAFIK MANUAL ---
class GoldChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.amber
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    // Menggambar gelombang grafik simulasi
    // Titik awal (kiri bawah)
    path.moveTo(0, size.height * 0.7);
    
    // Titik-titik gelombang (X, Y) -> Semakin kecil Y, semakin tinggi grafik
    path.quadraticBezierTo(size.width * 0.1, size.height * 0.8, size.width * 0.2, size.height * 0.5);
    path.quadraticBezierTo(size.width * 0.3, size.height * 0.2, size.width * 0.4, size.height * 0.4);
    path.quadraticBezierTo(size.width * 0.5, size.height * 0.6, size.width * 0.6, size.height * 0.3);
    path.quadraticBezierTo(size.width * 0.7, size.height * 0.1, size.width * 0.8, size.height * 0.4);
    path.quadraticBezierTo(size.width * 0.9, size.height * 0.6, size.width, size.height * 0.2);

    canvas.drawPath(path, paint);

    // Efek Gradient di bawah grafik
    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = LinearGradient(
        colors: [Colors.amber.withValues(alpha: 0.3), Colors.amber.withValues(alpha: 0.0)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final fillPath = Path.from(path);
    fillPath.lineTo(size.width, size.height);
    fillPath.lineTo(0, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ChartBackgroundPainter extends CustomPainter {
  final bool isDark;
  ChartBackgroundPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.withValues(alpha: 0.1)
      ..strokeWidth = 1;

    // Gambar garis grid horizontal
    double step = size.height / 4;
    for (int i = 1; i < 4; i++) {
      canvas.drawLine(Offset(0, step * i), Offset(size.width, step * i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}