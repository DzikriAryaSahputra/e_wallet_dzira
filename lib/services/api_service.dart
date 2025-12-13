import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // --- TRIK: MENGGUNAKAN COINGECKO API (PAX GOLD) ---
  // PAX Gold (PAXG) adalah token yang harganya 1:1 dengan Emas Asli.
  // URL ini Gratis, Tanpa API Key, dan Limitnya sangat longgar.
  
  final String _paxGoldUrl = 'https://api.coingecko.com/api/v3/simple/price?ids=pax-gold&vs_currencies=idr';

  // --- FUNGSI AMBIL HARGA EMAS (VIA PAXG) ---
  Future<double> getGoldPrice() async {
    try {
      final response = await http.get(Uri.parse(_paxGoldUrl));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // 1. Ambil harga 1 Troy Ounce dalam Rupiah
        // Struktur JSON: {"pax-gold": {"idr": 35000000}}
        double pricePerOunceIDR = (data['pax-gold']['idr'] as num).toDouble();

        // 2. Konversi ke Gram
        // 1 Troy Ounce = 31.1035 Gram
        double pricePerGram = pricePerOunceIDR / 31.1035;

        return pricePerGram;
      } else {
        // Jika CoinGecko sibuk (Rate Limit), pakai harga estimasi
        print("API Limit/Error: ${response.statusCode}");
        return 1550000.00; 
      }
    } catch (e) {
      print("Error Koneksi: $e");
      return 1550000.00;
    }
  }

  // --- HARGA CRYPTO LAIN (BTC & ETH) ---
  // Tetap sama, karena CoinGecko mendukung ini juga
  Future<Map<String, dynamic>> getCryptoPrices() async {
    try {
      final url = 'https://api.coingecko.com/api/v3/simple/price?ids=bitcoin,ethereum&vs_currencies=idr';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {};
      }
    } catch (e) {
      return {};
    }
  }
}