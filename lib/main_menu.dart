import 'package:flutter/material.dart';

// Import semua halaman lu
import 'home_page.dart';    
import 'jadwal_page.dart';  
import 'catatan_page.dart'; 
import 'profil_page.dart';  

class MainMenu extends StatefulWidget {
  const MainMenu({super.key});

  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> {
  int _selectedIndex = 0;
  final List<int> _history = []; 

  void _onItemTapped(int index) {
    if (_selectedIndex != index) {
      setState(() {
        _history.add(_selectedIndex); 
        _selectedIndex = index;
      });
    }
  }

  void _goBack() {
    setState(() {
      if (_history.isNotEmpty) {
        _selectedIndex = _history.removeLast();
      } else if (_selectedIndex != 0) {
        _selectedIndex = 0;
      }
    });
  }

  // FUNGSI BARU: Jalan Pintas ke Home
  void _goHome() {
    setState(() {
      _selectedIndex = 0;
      _history.clear(); // Bersihkan riwayat biar fresh dari awal
    });
  }

  // Kirim fungsi _goBack dan _goHome ke semua halaman
  List<Widget> get _pages => [
    HomePage(onNavigate: _onItemTapped), // Index 0
    JadwalPage(onBack: _goBack, onHome: _goHome),         // Index 1 
    CatatanPage(onBack: _goBack, onHome: _goHome),        // Index 2 
    ProfilPage(onBack: _goBack, onHome: _goHome),         // Index 3 
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05), 
              blurRadius: 10, 
              offset: const Offset(0, -5)
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF00796B), 
          unselectedItemColor: Colors.grey.shade400,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
          elevation: 0,
          type: BottomNavigationBarType.fixed, 
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_filled),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.access_time_filled),
              label: 'Jadwal',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.book),
              label: 'Jurnal',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}