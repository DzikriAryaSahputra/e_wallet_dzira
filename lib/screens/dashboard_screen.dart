import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// --- IMPORT LOCAL FILES ---
import '../providers/theme_provider.dart';
import '../providers/wallet_provider.dart';
import '../utils/app_colors.dart';
import '../models/transaction_model.dart';
import '../services/api_service.dart';

// --- IMPORT SCREEN NAVIGASI ---
import 'topup_screen.dart';
import 'transfer_screen.dart';
import 'gold_screen.dart';
import 'history_screen.dart';
import 'transaction_detail_screen.dart';
import 'profile_screen.dart';
import 'notification_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Format mata uang rupiah
  final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  
  // State untuk Nama User
  String _username = "Dzikri Arya Sahputra";

  // State untuk API Crypto
  late Future<Map<String, dynamic>> _cryptoFuture;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _loadUsername();
    // Load harga crypto saat aplikasi dibuka
    _cryptoFuture = _apiService.getCryptoPrices(); 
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
          // Fitur tarik ke bawah untuk refresh SEMUA data
          onRefresh: () async {
            await walletProvider.loadData(); // Refresh Saldo & Transaksi
            await _loadUsername(); // Refresh Nama
            setState(() {
              _cryptoFuture = _apiService.getCryptoPrices(); // Refresh Crypto
            });
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. HEADER (Welcome & Toggle Theme)
                _buildHeader(theme, themeProvider, isDark),
                
                const SizedBox(height: 25),

                // 2. KARTU SALDO (Provider)
                _buildBalanceCard(walletProvider),

                const SizedBox(height: 15),

                // 3. CRYPTO TICKER (REAL API) - Dengan Perbaikan Loading State
                _buildCryptoTicker(theme, isDark),

                const SizedBox(height: 25),

                // 4. TOMBOL MENU (TopUp, Transfer, Gold)
                _buildActionButtons(theme, isDark),

                const SizedBox(height: 30),

                // 5. JUDUL RIWAYAT
                _buildHistoryTitle(theme),
                
                const SizedBox(height: 15),

                // 6. LIST TRANSAKSI (Maksimal 5 item)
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
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Notif'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
        onTap: (index) {
          if (index == 1) {
            // Navigasi ke History
            Navigator.push(
              context, 
              MaterialPageRoute(builder: (context) => const HistoryScreen())
            );
          } else if (index == 2) {
             // Navigasi ke Notifikasi
             Navigator.push(
               context, 
               MaterialPageRoute(builder: (context) => const NotificationScreen())
             );
          } else if (index == 3) {
             // Navigasi ke Profil
             Navigator.push(
               context, 
               MaterialPageRoute(builder: (context) => const ProfileScreen())
             ).then((_) {
               // Reload nama saat kembali dari profil
               _loadUsername();
             });
          }
        },
      ),
    );
  }

  // --- WIDGET COMPONENTS ---

  Widget _buildHeader(ThemeData theme, ThemeProvider themeProvider, bool isDark) {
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
                fontSize: 14
              ),
            ),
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
        IconButton(
          style: IconButton.styleFrom(
            backgroundColor: theme.cardColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
            child: Text("Total Balance", style: GoogleFonts.poppins(color: Colors.white, fontSize: 12)),
          ),
          const SizedBox(height: 10),
          Text(
            currencyFormatter.format(walletProvider.balance),
            style: GoogleFonts.poppins(
              color: Colors.white, 
              fontSize: 32, 
              fontWeight: FontWeight.bold
            ),
          ),
        ],
      ),
    );
  }

  // WIDGET BARU: Menampilkan Harga Crypto dengan FIX LOADING STATE
  Widget _buildCryptoTicker(ThemeData theme, bool isDark) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _cryptoFuture,
      builder: (context, snapshot) {
        
        // KONDISI 1: SEDANG LOADING (Tampilkan Spinner, Jangan Hilang)
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: isDark ? Colors.white10 : Colors.grey.withValues(alpha: 0.1))
            ),
            child: Center(
              child: SizedBox(
                height: 20, 
                width: 20, 
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryLight)
              )
            ),
          );
        }

        // KONDISI 2: ERROR ATAU KOSONG
        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return Container(
             padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
             width: double.infinity,
             decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.red.withValues(alpha: 0.1))
            ),
             child: Text("Gagal memuat crypto", style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey), textAlign: TextAlign.center),
          );
        }

        // KONDISI 3: DATA BERHASIL DIMUAT
        final btc = snapshot.data!['bitcoin']['idr'];
        final eth = snapshot.data!['ethereum']['idr'];
        final fmt = NumberFormat.compactCurrency(locale: 'id_ID', symbol: 'Rp');

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: isDark ? Colors.white10 : Colors.grey.withValues(alpha: 0.1))
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // Info Bitcoin
              Row(children: [
                const Icon(Icons.currency_bitcoin, color: Colors.orange, size: 18),
                const SizedBox(width: 5),
                Text("BTC: ${fmt.format(btc)}", style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: theme.textTheme.bodyMedium?.color)),
              ]),
              // Garis Pemisah
              Container(width: 1, height: 20, color: Colors.grey.withValues(alpha: 0.3)), 
              // Info Ethereum
              Row(children: [
                const Icon(Icons.token, color: Colors.blue, size: 18), 
                const SizedBox(width: 5),
                Text("ETH: ${fmt.format(eth)}", style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: theme.textTheme.bodyMedium?.color)),
              ]),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionButtons(ThemeData theme, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        // 1. TOP UP
        _buildMenuButton(Icons.add, "Top Up", theme, isDark, onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const TopUpScreen()));
        }),
        // 2. TRANSFER
        _buildMenuButton(Icons.send, "Transfer", theme, isDark, onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const TransferScreen()));
        }),
        // 3. GOLD INVEST
        _buildMenuButton(Icons.monetization_on_outlined, "Gold Invest", theme, isDark, 
          isGoldMenu: true,
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const GoldScreen()));
          }
        ),
      ],
    );
  }

  Widget _buildMenuButton(IconData icon, String label, ThemeData theme, bool isDark, {required VoidCallback onTap, bool isGoldMenu = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            height: 65, width: 65,
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.withValues(alpha: 0.2)
              ),
              boxShadow: isDark ? [] : [
                BoxShadow(color: Colors.grey.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0,5))
              ],
            ),
            child: Icon(
              icon, 
              color: isGoldMenu ? Colors.amber : (isDark ? Colors.white : AppColors.primaryDark), 
              size: 30
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.poppins(color: theme.textTheme.bodySmall?.color, fontSize: 12, fontWeight: FontWeight.w500),
          )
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
             Navigator.push(context, MaterialPageRoute(builder: (context) => const HistoryScreen()));
          },
          child: Text(
            "See All",
            style: GoogleFonts.poppins(color: theme.textTheme.bodySmall?.color, fontSize: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionList(WalletProvider provider, ThemeData theme, bool isDark) {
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
            Icon(Icons.receipt_long, size: 40, color: Colors.grey.withValues(alpha: 0.5)),
            const SizedBox(height: 10),
            Text(
              "Belum ada transaksi",
              style: GoogleFonts.poppins(color: theme.textTheme.bodySmall?.color),
            ),
          ],
        ),
      );
    }

    // List Transaksi (Maksimal 5)
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: provider.transactions.length > 5 ? 5 : provider.transactions.length,
      itemBuilder: (context, index) {
        final trx = provider.transactions[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => TransactionDetailScreen(transaction: trx)));
          },
          child: _buildTransactionItem(trx, theme, isDark),
        );
      },
    );
  }

  Widget _buildTransactionItem(TransactionModel trx, ThemeData theme, bool isDark) {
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
          ? [BoxShadow(color: Colors.grey.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 5))] 
          : [],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkBackground : const Color(0xFFEEEFFF),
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
                Text(formattedDate, style: GoogleFonts.poppins(color: theme.textTheme.bodySmall?.color, fontSize: 12)),
              ],
            ),
          ),
          Text(
            "${isExpense ? '-' : '+'} ${currencyFormatter.format(trx.amount)}",
            style: GoogleFonts.poppins(
              color: isExpense ? (isDark ? Colors.white : Colors.black) : Colors.green,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}