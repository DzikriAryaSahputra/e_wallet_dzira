import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Kita tambahkan parameter '&include_24hr_change=true'
  final String _paxGoldUrl = 'https://api.coingecko.com/api/v3/simple/price?ids=pax-gold&vs_currencies=idr&include_24hr_change=true';

  // Return type diganti jadi Map agar bisa bawa 2 data: Harga & Perubahan
  Future<Map<String, double>> getGoldData() async {
    try {
      final response = await http.get(Uri.parse(_paxGoldUrl));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // 1. Ambil Harga IDR
        double priceIDR = (data['pax-gold']['idr'] as num).toDouble();
        // Konversi ke Gram (1 Troy Oz = 31.1035 Gram)
        double pricePerGram = priceIDR / 31.1035;

        // 2. Ambil Persentase Perubahan 24 Jam
        double change24h = (data['pax-gold']['idr_24h_change'] as num).toDouble();

        return {
          'price': pricePerGram,
          'change': change24h, // Ini yang akan menentukan warna merah/hijau
        };
      } else {
        return {'price': 1550000.00, 'change': 0.0};
      }
    } catch (e) {
      print("Error: $e");
      return {'price': 1550000.00, 'change': 0.0};
    }
  }

  // --- CRYPTO (TETAP SAMA) ---
  Future<Map<String, dynamic>> getCryptoPrices() async {
    try {
      final url = 'https://api.coingecko.com/api/v3/simple/price?ids=bitcoin,ethereum&vs_currencies=idr&include_24hr_change=true';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) return json.decode(response.body);
      return {};
    } catch (e) {
      return {};
    }
  }
}