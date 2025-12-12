import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart'; // Untuk format tanggal Indonesia

// Import file lokal
import 'screens/dashboard_screen.dart';
import 'providers/theme_provider.dart';
import 'providers/wallet_provider.dart';
import 'utils/app_colors.dart';
import 'screens/onboarding_screen.dart'; // Tambahkan ini

void main() async {
  // Pastikan binding terinisialisasi sebelum menjalankan kode async
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inisialisasi format tanggal bahasa Indonesia
  await initializeDateFormatting('id_ID', null);

  runApp(
    // SETUP MULTI PROVIDER (Wajib untuk UAS)
    MultiProvider(
      providers: [
        // 1. Provider untuk Tema (Dark/Light Mode)
        ChangeNotifierProvider(create: (_) => ThemeProvider()..loadTheme()),
        
        // 2. Provider untuk Keuangan (Saldo & Transaksi)
        // Kita panggil loadData() agar saat buka aplikasi, data langsung muncul
        ChangeNotifierProvider(create: (_) => WalletProvider()..loadData()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Ambil state tema dari Provider untuk menentukan mode saat ini
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false, // Hilangkan banner debug di pojok kanan
      title: 'DZIRA Wallet',
      
      // --- KONFIGURASI TEMA TERANG (LIGHT MODE) ---
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: AppColors.lightBackground,
        cardColor: AppColors.lightCard,
        primaryColor: AppColors.primaryDark,
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: AppColors.lightText),
          bodySmall: TextStyle(color: AppColors.lightTextSecondary),
        ),
        colorScheme: const ColorScheme.light(
          primary: AppColors.primaryDark,
          secondary: AppColors.primaryLight,
        ),
        useMaterial3: true,
      ),

      // --- KONFIGURASI TEMA GELAP (DARK MODE) ---
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.darkBackground,
        cardColor: AppColors.darkCard,
        primaryColor: AppColors.primaryLight,
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: AppColors.darkText),
          bodySmall: TextStyle(color: AppColors.darkTextSecondary),
        ),
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primaryLight,
          secondary: AppColors.primaryDark,
        ),
        useMaterial3: true,
      ),

      // Tentukan mode berdasarkan tombol yang diklik user
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      
      // Halaman pertama yang dibuka
      home: const OnboardingScreen(),
    );
  }
}