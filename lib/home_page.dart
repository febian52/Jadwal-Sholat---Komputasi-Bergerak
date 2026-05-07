import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  final Function(int) onNavigate;

  const HomePage({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              const Text(
                "Assalamu'alaikum",
                style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 5),    
              const SizedBox(height: 30),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00796B), Color(0xFF004D40)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24), 
                  boxShadow: [
                    BoxShadow(color: const Color(0xFF004D40).withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10)),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.mosque, color: Color(0xFFFFD700), size: 40),
                          SizedBox(height: 20),
                          Text(
                            "Mari tingkatkan\nibadah hari ini.",
                            style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, height: 1.3),
                          ),
                          SizedBox(height: 10),
                          Text(
                            "Pilih menu di bawah untuk memulai",
                            style: TextStyle(color: Colors.white70, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    const Opacity(
                      opacity: 0.2,
                      child: Icon(Icons.brightness_3, size: 80, color: Colors.white),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              const Text(
                "Menu Utama",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF004D40)),
              ),
              const SizedBox(height: 20),

              _buildPremiumMenuCard(
                title: "Jadwal Sholat",
                subtitle: "Cari jadwal sholat akurat berdasarkan kota",
                icon: Icons.access_time_filled,
                color: Colors.teal.shade600,
                lightColor: Colors.teal.shade50,
                onTap: () => onNavigate(1),
              ),
              _buildPremiumMenuCard(
                title: "Jurnal Ibadah",
                subtitle: "Catat dan pantau aktivitas ibadah harianmu",
                icon: Icons.book,
                color: Colors.orange.shade600,
                lightColor: Colors.orange.shade50,
                onTap: () => onNavigate(2),
              ),
              _buildPremiumMenuCard(
                title: "Profil Saya",
                subtitle: "Informasi data diri dan kontak personal",
                icon: Icons.person,
                color: Colors.blue.shade600,
                lightColor: Colors.blue.shade50,
                onTap: () => onNavigate(3),
              ),
              
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPremiumMenuCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color lightColor,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08), 
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          splashColor: lightColor,
          highlightColor: lightColor.withOpacity(0.5),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: lightColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                // PANAH SUDAH DISAMAKAN DENGAN PROFIL (Tanpa lingkaran background)
                const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }
}