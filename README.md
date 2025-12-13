# DZIRA Wallet - Smart E-Wallet & Investment Simulation

**DZIRA Wallet** adalah aplikasi mobile berbasis Flutter yang menggabungkan fungsi dompet digital (E-Wallet) dengan simulasi investasi aset digital. Aplikasi ini dirancang untuk memenuhi tugas **Ujian Akhir Semester (UAS) Pemrograman Mobile**.

Aplikasi ini tidak hanya mencatat transaksi keuangan, tetapi juga terintegrasi dengan **API Real-time** untuk memantau harga pasar Emas dan Kripto secara langsung.

## 📱 Fitur Unggulan

### 1. 💰 Smart Transaction System
* **Top Up & Transfer:** Simulasi pengisian saldo dan transfer antar pengguna dengan validasi saldo cerdas (tidak bisa transfer jika saldo kurang).
* **Transaction History:** Riwayat transaksi tercatat secara permanen menggunakan database lokal (**SQLite**), lengkap dengan detail tanggal, tipe, dan nominal.

### 2. 📈 Real-Time Investment Simulation
* **Gold Investment:** Simulasi jual-beli emas mengikuti harga pasar dunia secara *real-time*.
    * *Smart Feature:* Menggunakan API Proxy (PAX Gold) untuk mendapatkan data harga emas *unlimited* tanpa batasan kuota API berbayar.
    * *Dynamic Pricing:* Harga beli dan harga jual (buyback) dihitung otomatis dengan spread yang realistis.
    * *Custom Chart:* Visualisasi grafik harga emas menggunakan teknik rendering `CustomPainter`.
* **Crypto Ticker:** Memantau harga Bitcoin (BTC) dan Ethereum (ETH) secara langsung di Dashboard (Live Update).

### 3. 🎨 Modern User Interface (UI/UX)
* **Onboarding Screen:** Halaman pengenalan aplikasi yang interaktif saat pertama kali dibuka.
* **Dark Mode & Light Mode:** Dukungan tema gelap dan terang yang dapat diganti secara instan (State Management).
* **Dynamic Notification:** Pusat notifikasi untuk info transaksi dan promo.

---

## 🛠️ Tech Stack (Teknologi yang Digunakan)

Aplikasi ini dibangun menggunakan teknologi dan *library* modern:

* **Framework:** [Flutter](https://flutter.dev/) (SDK 3.x)
* **Language:** Dart
* **State Management:** [Provider](https://pub.dev/packages/provider) (Untuk pengelolaan data Saldo, Tema, dan Transaksi yang reaktif).
* **Local Database:** [SQFlite](https://pub.dev/packages/sqflite) (Menyimpan riwayat transaksi secara persisten di HP).
* **Local Storage:** [Shared Preferences](https://pub.dev/packages/shared_preferences) (Menyimpan preferensi User & Tema).
* **Networking (API):** [HTTP](https://pub.dev/packages/http) (Mengambil data JSON dari CoinGecko & GoldAPI).
* **Formatting:** [Intl](https://pub.dev/packages/intl) (Format mata uang Rupiah & Tanggal).
* **Design:** Google Fonts & Cupertino Icons.

---

## 🔗 Integrasi API

Aplikasi ini menggunakan pendekatan *Hybrid API* untuk mendapatkan data pasar:

1.  **Gold Price (Emas):**
    Menggunakan *endpoint* **CoinGecko** untuk aset **PAX Gold (PAXG)**.
    * *Alasan:* Memberikan data harga emas yang akurat (1:1 dengan emas fisik) namun dengan limit akses yang jauh lebih longgar dibandingkan API Komoditas konvensional, memastikan aplikasi tidak error saat demo presentasi.
2.  **Crypto Price:**
    Menggunakan **CoinGecko API** untuk mengambil harga `bitcoin` dan `ethereum` dalam konversi IDR (Rupiah).

---

## 🚀 Cara Instalasi

1.  **Clone Repository:**
    ```bash
    git clone [https://github.com/DzikriAryaSahputra/e_wallet_dzira](https://github.com/DzikriAryaSahputra/e_wallet_dzira)
    ```
2.  **Install Dependencies:**
    ```bash
    flutter pub get
    ```
3.  **Generate Assets (Icons & Splash):**
    ```bash
    dart run flutter_launcher_icons
    dart run flutter_native_splash:create
    ```
4.  **Run App:**
    ```bash
    flutter run
    ```

---

## 👨‍💻 Identitas Pengembang

Proyek ini dibuat dan dikembangkan oleh:

* **Nama:** Dzikri Arya Sahputra
* **NIM:** 701230035
* **Kelas:** Pemrograman Mobile
* **Kampus:** UIN Sulthan Thaha Saifuddin Jambi

---

*Copyright © 2025 DZIRA Wallet. All Rights Reserved.*