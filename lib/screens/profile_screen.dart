import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/theme_provider.dart';
import '../providers/wallet_provider.dart';
import '../utils/app_colors.dart';
import 'notification_screen.dart'; // IMPORT BARU: Agar bisa navigasi ke notifikasi

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _username = "Dzikri Arya Sahputra"; 

  @override
  void initState() {
    super.initState();
    _loadUsername();
  }

  Future<void> _loadUsername() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _username = prefs.getString('username') ?? "Dzikri Arya Sahputra";
    });
  }

  Future<void> _updateUsername(String newName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('username', newName);
    setState(() => _username = newName);
  }

  void _showEditNameDialog() {
    TextEditingController controller = TextEditingController(text: _username);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Ganti Nama"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Masukkan nama baru"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                _updateUsername(controller.text);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Nama berhasil disimpan!")));
              }
            },
            child: const Text("Simpan"),
          )
        ],
      ),
    );
  }

  void _confirmReset() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Reset Aplikasi?", style: TextStyle(color: Colors.red)),
        content: const Text("Semua riwayat transaksi dan saldo akan dihapus permanen. Tindakan ini tidak bisa dibatalkan."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          TextButton(
            onPressed: () async {
              await Provider.of<WalletProvider>(context, listen: false).resetWallet();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Aplikasi berhasil di-reset")));
            },
            child: const Text("Hapus Semua", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: Text("Profil Saya", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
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
        child: Column(
          children: [
            // 1. FOTO PROFIL (Asset Local)
            Center(
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primaryLight, width: 3),
                      boxShadow: [
                        BoxShadow(color: AppColors.primaryLight.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 5))
                      ]
                    ),
                    child: const CircleAvatar(
                      radius: 60,
                      backgroundImage: AssetImage('assets/images/dzikriaryasahputra.jpeg'), 
                      backgroundColor: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    _username,
                    style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: theme.textTheme.bodyMedium?.color),
                  ),
                  Text(
                    "Sistem Informasi 5A",
                    style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: _showEditNameDialog,
                    icon: const Icon(Icons.edit, size: 16, color: Colors.white),
                    label: const Text("Edit Nama", style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryLight,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 2. MENU PENGATURAN
            _buildSectionTitle("Pengaturan"),
            _buildMenuItem(
              context, 
              icon: isDark ? Icons.light_mode : Icons.dark_mode, 
              title: "Tema Aplikasi",
              subtitle: isDark ? "Mode Gelap (Aktif)" : "Mode Terang (Aktif)",
              trailing: Switch(
                value: isDark, 
                activeColor: AppColors.primaryLight,
                onChanged: (val) => themeProvider.toggleTheme(),
              ),
              onTap: () => themeProvider.toggleTheme(),
            ),
            
            // --- UPDATE DI SINI: Menu Notifikasi Berfungsi ---
            _buildMenuItem(
              context, 
              icon: Icons.notifications_outlined, 
              title: "Notifikasi",
              subtitle: "Lihat notifikasi terbaru",
              onTap: () {
                // Navigasi ke NotificationScreen
                Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (context) => const NotificationScreen())
                );
              },
            ),

            const SizedBox(height: 20),

            // 3. MENU LAINNYA
            _buildSectionTitle("Lainnya"),
            _buildMenuItem(
              context, 
              icon: Icons.info_outline, 
              title: "Tentang Aplikasi",
              subtitle: "Versi 1.0.0 (UAS Project)",
              onTap: () {
                showAboutDialog(
                  context: context, 
                  applicationName: "DZIRA",
                  applicationVersion: "1.0.0",
                  applicationLegalese: "Dibuat untuk tugas UAS Pemrograman Mobile 5A.\nNama: Dzikri Arya Sahputra\nNIM: 701230035",
                );
              },
            ),
            _buildMenuItem(
              context, 
              icon: Icons.delete_forever, 
              title: "Hapus Data",
              subtitle: "Reset saldo dan riwayat",
              isDestructive: true,
              onTap: _confirmReset,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 5),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey),
        ),
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, {required IconData icon, required String title, String? subtitle, Widget? trailing, required VoidCallback onTap, bool isDestructive = false}) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.grey.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 5))
        ],
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isDestructive ? Colors.red.withValues(alpha: 0.1) : theme.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: isDestructive ? Colors.red : theme.primaryColor),
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500, color: isDestructive ? Colors.red : theme.textTheme.bodyMedium?.color),
        ),
        subtitle: subtitle != null ? Text(subtitle, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)) : null,
        trailing: trailing ?? const Icon(Icons.chevron_right, color: Colors.grey),
      ),
    );
  }
}