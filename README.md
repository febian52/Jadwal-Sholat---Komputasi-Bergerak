# 🕌 Aplikasi Jadwal Sholat & Jurnal Ibadah

![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)
![Dart](https://img.shields.io/badge/dart-%230175C2.svg?style=for-the-badge&logo=dart&logoColor=white)
![SQLite](https://img.shields.io/badge/sqlite-%2307405e.svg?style=for-the-badge&logo=sqlite&logoColor=white)

Sebuah aplikasi *mobile* berbasis Flutter yang dirancang untuk memudahkan pengguna dalam melihat jadwal sholat secara *real-time* di seluruh kota/kabupaten di Indonesia, sekaligus menyediakan fitur pencatatan ibadah harian.

Aplikasi ini dikembangkan sebagai *Mini Project* untuk mata kuliah **Komputasi Bergerak** di Politeknik Manufaktur Bandung (POLMAN).

---

## ✨ Fitur Utama

- **⏱️ Jadwal Sholat Real-Time:** Menampilkan jadwal sholat (Subuh, Dzuhur, Ashar, Maghrib, Isya) berdasarkan lokasi kota/kabupaten menggunakan integrasi API dari **MyQuran**.
- **🔍 Pencarian Cepat:** Fitur pencarian kota yang responsif dengan desain UI kapsul yang modern.
- **📖 Jurnal Ibadah (CRUD):** Fitur pencatatan riwayat ibadah harian yang disimpan secara lokal menggunakan database **SQLite**. Pengguna dapat menambah, mengedit, dan menghapus catatan.
- **👤 Profil Dinamis:** Halaman profil pengguna yang interaktif. Mendukung fitur edit data diri, ubah foto profil langsung dari Galeri HP (*Image Picker*), dan penyimpanan data persisten (*Shared Preferences*).
- **🔗 Integrasi Sosial Media:** Tombol akses cepat menuju profil Instagram, TikTok, LinkedIn, dan GitHub menggunakan *URL Launcher*.
- **📱 Modern UI/UX:** Dilengkapi dengan *Splash Screen*, *Bottom Navigation Bar*, serta transisi dan tampilan yang elegan dengan tema *Teal*.

---

## 🛠️ Teknologi & *Packages*

Proyek ini dibangun menggunakan *framework* **Flutter** dengan bahasa pemrograman **Dart**. Berikut adalah beberapa *packages* utama yang digunakan:

- `http` - Mengambil data API Jadwal Sholat.
- `sqflite` - Manajemen database lokal untuk Jurnal Ibadah.
- `image_picker` - Akses galeri perangkat untuk mengubah foto profil.
- `shared_preferences` - Penyimpanan data ringan persisten untuk informasi profil.
- `url_launcher` - Membuka tautan eksternal (Sosial Media & GitHub).
- `intl` - Pemformatan tanggal (*Date Formatting*).

---

## 🚀 Cara Menjalankan Aplikasi

Ikuti langkah-langkah berikut untuk menjalankan aplikasi ini di lokal *environment* Anda:

1. **Clone Repository**
   ```bash
   git clone [https://github.com/febian52/Jadwal-Sholat---Komputasi-Bergerak.git](https://github.com/febian52/Jadwal-Sholat---Komputasi-Bergerak.git)