
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_colors.dart';
import 'dashboard_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    // Kita paksa tema gelap untuk halaman intro agar terlihat premium seperti referensi
    return Scaffold(
      backgroundColor: const Color(0xFF181920), 
      body: SafeArea(
        child: Column(
          children: [
            // BAGIAN ATAS: TOMBOL SKIP
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: () => _goToDashboard(),
                child: Text("Skip", style: GoogleFonts.poppins(color: Colors.grey)),
              ),
            ),

            // BAGIAN TENGAH: HALAMAN KONTEN (PAGEVIEW)
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                children: [
                  // --- HALAMAN 1: SELAMAT DATANG ---
                  _buildPage(
                    image: Icons.account_balance_wallet_rounded, // Bisa diganti gambar aset
                    title: "Selamat Datang di\nDZIRA",
                    description: "Kelola keuangan pribadi dan investasi emas Anda dalam satu genggaman tangan.\n\nApa itu DZIRA?\nDZIRA Kepanjangan dari Dzikri Arya",
                    color: AppColors.primaryLight,
                  ),

                  // --- HALAMAN 2: KETERANGAN & PEMBUAT ---
                  _buildPage(
                    image: Icons.verified_user_rounded,
                    title: "Simulasi Keuangan\nCerdas & Aman",
                    description: "Aplikasi ini dibuat untuk memenuhi UAS Pemrograman Mobile\n\nCreated by:\nDzikri Arya Sahputra (NIM: 701230035)\ngithub.com/DzikriAryaSahputra\n\nDosen Pengampu:\nAhmad Nasukha, S.Hum., M.S.I",
                    color: Colors.purpleAccent,
                  ),
                ],
              ),
            ),

            // BAGIAN BAWAH: INDIKATOR & TOMBOL
            Container(
              padding: const EdgeInsets.all(25),
              child: Column(
                children: [
                  // Indikator Titik (Dots)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(2, (index) => _buildDot(index)),
                  ),
                  const SizedBox(height: 30),

                  // Tombol Aksi
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_currentPage == 0) {
                          // Jika halaman 1, pindah ke halaman 2
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.ease,
                          );
                        } else {
                          // Jika halaman 2, masuk ke Dashboard
                          _goToDashboard();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _currentPage == 0 ? AppColors.primaryLight : const Color(0xFF6C63FF), // Warna berubah
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        elevation: 10,
                        shadowColor: (_currentPage == 0 ? AppColors.primaryLight : const Color(0xFF6C63FF)).withValues(alpha: 0.4),
                      ),
                      child: Text(
                        _currentPage == 0 ? "Next" : "Get Started",
                        style: GoogleFonts.poppins(
                          fontSize: 18, 
                          fontWeight: FontWeight.bold, 
                          color: Colors.white
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _goToDashboard() {
    // Navigasi ke Dashboard dan hapus halaman onboarding dari riwayat back button
    Navigator.pushReplacement(
      context, 
      MaterialPageRoute(builder: (context) => const DashboardScreen())
    );
  }

  // Widget untuk Konten Halaman
  Widget _buildPage({required IconData image, required String title, required String description, required Color color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Gambar / Icon Besar (Ada efek glow di belakangnya)
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.1),
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.2), blurRadius: 40, spreadRadius: 10)
              ]
            ),
            child: Icon(image, size: 100, color: color),
          ),
          const SizedBox(height: 40),
          
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 20),
          
          Text(
            description,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // Widget Indikator Titik
  Widget _buildDot(int index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(horizontal: 5),
      height: 8,
      width: _currentPage == index ? 25 : 8, // Titik aktif lebih panjang
      decoration: BoxDecoration(
        color: _currentPage == index ? Colors.white : Colors.white24,
        borderRadius: BorderRadius.circular(5),
      ),
    );
  }
}