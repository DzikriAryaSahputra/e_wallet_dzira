import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Import SharedPrefs

// --- IMPORT SEMUA FILE PENDUKUNG ---
import '../providers/theme_provider.dart';
import '../providers/wallet_provider.dart';
import '../utils/app_colors.dart';
import '../models/transaction_model.dart';
import 'topup_screen.dart';
import 'gold_screen.dart';
import 'history_screen.dart';
import 'transaction_detail_screen.dart';
import 'profile_screen.dart'; // Import Profile Screen
import 'notification_screen.dart'; // Tambahkan ini di atas
import 'transfer_screen.dart'; // Tambahkan ini di bagian atas

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Format mata uang rupiah
  final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  // Variabel untuk menyimpan nama user
  String _username = "Dzikri Arya Sahputra";

  @override
  void initState() {
    super.initState();
    _loadUsername();
  }

  // Fungsi memuat nama dari penyimpanan lokal
  Future<void> _loadUsername() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _username = prefs.getString('username') ?? "Dzikri Arya Sahputra";
    });
  }

  @override
  Widget build(BuildContext context) {
    // 1. Ambil Data dari Provider
    final themeProvider = Provider.of<ThemeProvider>(context);
    final walletProvider = Provider.of<WalletProvider>(context);

    // 2. Ambil Tema Saat Ini
    final theme = Theme.of(context);
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          // Fitur tarik ke bawah untuk refresh data saldo & transaksi
          onRefresh: () async {
            await walletProvider.loadData();
            await _loadUsername(); // Refresh nama juga
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER (Welcome & Toggle Theme)
                _buildHeader(theme, themeProvider, isDark),

                const SizedBox(height: 25),

                // KARTU SALDO (Provider)
                _buildBalanceCard(walletProvider),

                const SizedBox(height: 25),

                // TOMBOL MENU (TopUp, Transfer, Gold)
                _buildActionButtons(theme, isDark),

                const SizedBox(height: 30),

                // JUDUL RIWAYAT
                _buildHistoryTitle(theme),

                const SizedBox(height: 15),

                // LIST TRANSAKSI (Maksimal 5 item)
                _buildTransactionList(walletProvider, theme, isDark),
              ],
            ),
          ),
        ),
      ),

      // BOTTOM NAVIGATION BAR
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: theme.cardColor,
        selectedItemColor: AppColors.primaryLight,
        unselectedItemColor: Colors.grey,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed,
        currentIndex: 0, // Posisi aktif di Home
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Notif',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
        onTap: (index) {
          if (index == 1) {
            // Navigasi ke Halaman History Penuh
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const HistoryScreen()),
            );
          } else if (index == 2) {
            // --- UBAH DARI SNACKBAR KE NAVIGASI ---
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const NotificationScreen(),
              ),
            );
          } else if (index == 3) {
            // Navigasi ke Profil
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            ).then((_) {
              // PENTING: Saat kembali dari profil, reload nama user agar update
              _loadUsername();
            });
          }
        },
      ),
    );
  }

  // --- WIDGET COMPONENTS ---

  Widget _buildHeader(
    ThemeData theme,
    ThemeProvider themeProvider,
    bool isDark,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Welcome👋,",
              style: GoogleFonts.poppins(
                color: theme.textTheme.bodySmall?.color,
                fontSize: 14,
              ),
            ),
            // Menampilkan Nama Variabel (Bukan Hardcode lagi)
            Text(
              _username,
              style: GoogleFonts.poppins(
                color: theme.textTheme.bodyMedium?.color,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        // Tombol Ganti Tema
        IconButton(
          style: IconButton.styleFrom(
            backgroundColor: theme.cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: Icon(
            isDark ? Icons.light_mode : Icons.dark_mode,
            color: isDark ? Colors.amber : Colors.grey[800],
          ),
          onPressed: () {
            themeProvider.toggleTheme();
          },
        ),
      ],
    );
  }

  Widget _buildBalanceCard(WalletProvider walletProvider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryDark, AppColors.primaryLight],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.5),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              "Total Balance",
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
            ),
          ),
          const SizedBox(height: 10),
          // Data Saldo dari Provider
          Text(
            currencyFormatter.format(walletProvider.balance),
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(ThemeData theme, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        // 1. TOP UP
        _buildMenuButton(
          Icons.add,
          "Top Up",
          theme,
          isDark,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TopUpScreen()),
            );
          },
        ),
        // 2. TRANSFER (Placeholder)
        // ... di dalam _buildActionButtons ...

        // 2. TRANSFER (SUDAH AKTIF)
        _buildMenuButton(
          Icons.send,
          "Transfer",
          theme,
          isDark,
          onTap: () {
            // Navigasi ke Halaman Transfer
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TransferScreen()),
            );
          },
        ),
        // 3. GOLD INVEST (Menu Emas)
        _buildMenuButton(
          Icons.monetization_on_outlined,
          "Gold Invest",
          theme,
          isDark,
          isGoldMenu: true,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const GoldScreen()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildMenuButton(
    IconData icon,
    String label,
    ThemeData theme,
    bool isDark, {
    required VoidCallback onTap,
    bool isGoldMenu = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            height: 65,
            width: 65,
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.grey.withValues(alpha: 0.2),
              ),
              boxShadow: isDark
                  ? []
                  : [
                      BoxShadow(
                        color: Colors.grey.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
            ),
            child: Icon(
              icon,
              color: isGoldMenu
                  ? Colors.amber
                  : (isDark ? Colors.white : AppColors.primaryDark),
              size: 30,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: theme.textTheme.bodySmall?.color,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryTitle(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Last Activity",
          style: GoogleFonts.poppins(
            color: theme.textTheme.bodyMedium?.color,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const HistoryScreen()),
            );
          },
          child: Text(
            "See All",
            style: GoogleFonts.poppins(
              color: theme.textTheme.bodySmall?.color,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionList(
    WalletProvider provider,
    ThemeData theme,
    bool isDark,
  ) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.transactions.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        width: double.infinity,
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
        ),
        child: Column(
          children: [
            Icon(
              Icons.receipt_long,
              size: 40,
              color: Colors.grey.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 10),
            Text(
              "Belum ada transaksi",
              style: GoogleFonts.poppins(
                color: theme.textTheme.bodySmall?.color,
              ),
            ),
          ],
        ),
      );
    }

    // List Transaksi (Maksimal 5)
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: provider.transactions.length > 5
          ? 5
          : provider.transactions.length,
      itemBuilder: (context, index) {
        final trx = provider.transactions[index];
        // BUNGKUS DENGAN GESTURE DETECTOR AGAR BISA DIKLIK KE DETAIL
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TransactionDetailScreen(transaction: trx),
              ),
            );
          },
          child: _buildTransactionItem(trx, theme, isDark),
        );
      },
    );
  }

  Widget _buildTransactionItem(
    TransactionModel trx,
    ThemeData theme,
    bool isDark,
  ) {
    bool isExpense = trx.type == 'transfer' || trx.type == 'buy_gold';
    IconData icon;
    Color iconColor;

    switch (trx.type) {
      case 'topup':
        icon = Icons.arrow_downward;
        iconColor = Colors.green;
        break;
      case 'buy_gold':
        icon = Icons.monetization_on;
        iconColor = Colors.amber;
        break;
      case 'sell_gold':
        icon = Icons.trending_up;
        iconColor = Colors.green;
        break;
      default: // transfer
        icon = Icons.arrow_upward;
        iconColor = Colors.redAccent;
    }

    DateTime date = DateTime.parse(trx.date);
    String formattedDate = DateFormat('dd MMM yyyy').format(date);

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: theme.brightness == Brightness.light
            ? [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ]
            : [],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkBackground
                  : const Color(0xFFEEEFFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trx.title,
                  style: GoogleFonts.poppins(
                    color: theme.textTheme.bodyMedium?.color,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  formattedDate,
                  style: GoogleFonts.poppins(
                    color: theme.textTheme.bodySmall?.color,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            "${isExpense ? '-' : '+'} ${currencyFormatter.format(trx.amount)}",
            style: GoogleFonts.poppins(
              color: isExpense
                  ? (isDark ? Colors.white : Colors.black)
                  : Colors.green,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
