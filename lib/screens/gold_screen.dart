import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/wallet_provider.dart';
import '../services/api_service.dart';

class GoldScreen extends StatefulWidget {
  const GoldScreen({super.key});

  @override
  State<GoldScreen> createState() => _GoldScreenState();
}

class _GoldScreenState extends State<GoldScreen> {
  double _buyPrice = 0; 
  double _sellPrice = 0;
  double _priceChange = 0.0; // Variabel baru untuk persentase
  
  final TextEditingController _amountController = TextEditingController();
  final ApiService _apiService = ApiService();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGoldData();
  }

  Future<void> _loadGoldData() async {
    setState(() => _isLoading = true);

    // Panggil fungsi baru getGoldData (return Map)
    final data = await _apiService.getGoldData();
    
    if (mounted) {
      setState(() {
        _buyPrice = data['price']!;
        _priceChange = data['change']!; // Ambil data perubahan
        
        // Spread 4% untuk harga jual
        _sellPrice = _buyPrice * 0.96; 
        _isLoading = false;
      });
    }
  }

  void _showTransactionDialog(bool isBuying) {
    if (_buyPrice == 0) return;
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
                Text(isBuying ? "Beli Emas" : "Jual Emas", style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: isBuying ? "Nominal Rupiah" : "Jumlah Gram 0.001",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (_amountController.text.isEmpty) return;
                      double val = double.parse(_amountController.text.replaceAll(',', '.'));
                      Navigator.pop(context);
                      if (isBuying) {
                        bool success = await wallet.buyGold(val, _buyPrice);
                        if(!success) _showError("Saldo kurang!"); else _showSuccess("Beli Berhasil!");
                      } else {
                        bool success = await wallet.sellGold(val, _sellPrice);
                        if(!success) _showError("Emas kurang!"); else _showSuccess("Jual Berhasil!");
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isBuying ? Colors.green : Colors.red,
                      foregroundColor: Colors.white
                    ),
                    child: const Text("Konfirmasi"),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  void _showError(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  void _showSuccess(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.green));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wallet = Provider.of<WalletProvider>(context);
    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    double goldValue = wallet.goldBalance * (_sellPrice == 0 ? _buyPrice : _sellPrice);

    // Tentukan Warna & Icon berdasarkan perubahan harga
    bool isNegative = _priceChange < 0;
    Color changeColor = isNegative ? Colors.red : Colors.green;
    IconData changeIcon = isNegative ? Icons.arrow_drop_down : Icons.arrow_drop_up;

    return Scaffold(
      appBar: AppBar(
        title: Text("Investasi Emas", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: theme.scaffoldBackgroundColor,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: theme.iconTheme.color),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadGoldData)
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 1. GRAFIK ESTETIK + INDIKATOR PERUBAHAN
            Container(
              height: 240, // Sedikit diperbesar
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, 5))],
              ),
              child: Stack(
                children: [
                  Positioned.fill(child: CustomPaint(painter: ChartBackgroundPainter(isDark: theme.brightness == Brightness.dark))),
                  
                  // Grafik Lengkung (Estetik)
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: CustomPaint(painter: GoldChartPainter()),
                    ),
                  ),

                  // Informasi Harga
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Harga Beli (Live)", style: GoogleFonts.poppins(color: Colors.grey, fontSize: 12)),
                      _isLoading 
                          ? Text("Loading...", style: GoogleFonts.poppins(fontSize: 18, color: Colors.grey))
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  currencyFormatter.format(_buyPrice),
                                  style: GoogleFonts.poppins(color: Colors.amber, fontSize: 26, fontWeight: FontWeight.bold),
                                ),
                                // --- INDIKATOR MERAH/HIJAU DISINI ---
                                Row(
                                  children: [
                                    Icon(changeIcon, color: changeColor, size: 20),
                                    Text(
                                      "${_priceChange.toStringAsFixed(2)}% (24h)",
                                      style: GoogleFonts.poppins(
                                        color: changeColor,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14
                                      ),
                                    ),
                                  ],
                                )
                              ],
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
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Total Aset Emas", style: GoogleFonts.poppins(color: Colors.black54, fontWeight: FontWeight.w600)),
                      Text("${wallet.goldBalance.toStringAsFixed(3)} g", style: GoogleFonts.poppins(color: Colors.black87, fontSize: 28, fontWeight: FontWeight.bold)),
                      Text("≈ ${currencyFormatter.format(goldValue)}", style: GoogleFonts.poppins(color: Colors.black54, fontSize: 14)),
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
                  child: ElevatedButton.icon(
                    onPressed: () => _showTransactionDialog(true),
                    icon: const Icon(Icons.arrow_downward, color: Colors.white),
                    label: Text("Beli", style: GoogleFonts.poppins(color: Colors.white)),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showTransactionDialog(false),
                    icon: const Icon(Icons.arrow_upward, color: Colors.white),
                    label: Text("Jual", style: GoogleFonts.poppins(color: Colors.white)),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// --- GRAFIK VERSI AWAL (ESTETIK / STATIC) ---
// Dikembalikan sesuai permintaan, tidak perlu data dinamis
class GoldChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.amber
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(0, size.height * 0.7);
    
    // Kurva Bezier Statis (Bentuk Gelombang Indah)
    path.quadraticBezierTo(size.width * 0.1, size.height * 0.8, size.width * 0.2, size.height * 0.5);
    path.quadraticBezierTo(size.width * 0.3, size.height * 0.2, size.width * 0.4, size.height * 0.4);
    path.quadraticBezierTo(size.width * 0.5, size.height * 0.6, size.width * 0.6, size.height * 0.3);
    path.quadraticBezierTo(size.width * 0.7, size.height * 0.1, size.width * 0.8, size.height * 0.4);
    path.quadraticBezierTo(size.width * 0.9, size.height * 0.6, size.width, size.height * 0.2);

    canvas.drawPath(path, paint);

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

    double step = size.height / 4;
    for (int i = 1; i < 4; i++) {
      canvas.drawLine(Offset(0, step * i), Offset(size.width, step * i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}