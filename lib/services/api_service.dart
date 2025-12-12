import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Kita gunakan API publik gratis dari MetalPriceAPI (atau simulasi jika limit habis)
  // Endpoint ini contoh untuk mengambil harga emas (XAU) dalam IDR
  final String _baseUrl = 'https://api.metalpriceapi.com/v1/latest';
  final String _apiKey = 'YOUR_API_KEY_HERE'; // Nanti kita isi atau pakai dummy

  Future<double> getGoldPrice() async {
    try {
      // SEMENTARA: Kita return harga dummy dulu agar aplikasi bisa jalan tanpa internet
      // Nanti kita uncomment kode API aslinya saat tahap testing koneksi
      await Future.delayed(Duration(seconds: 1)); // Simulasi loading [cite: 50]
      return 1500000.00; // Harga emas simulasi per gram (Rp 1.5jt)
      
      /* // KODE API ASLI (Disimpan dulu)
      final response = await http.get(Uri.parse('$_baseUrl?api_key=$_apiKey&base=IDR&currencies=XAU'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['rates']['XAU']; 
      } else {
        throw Exception('Gagal memuat harga emas');
      }
      */
    } catch (e) {
      throw Exception('Error koneksi: $e');
    }
  }
}