import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class JadwalPage extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onHome; // TAMBAHAN: Menerima fungsi onHome

  const JadwalPage({super.key, required this.onBack, required this.onHome});

  @override
  State<JadwalPage> createState() => _JadwalPageState();
}

class _JadwalPageState extends State<JadwalPage> {
  TextEditingController searchController = TextEditingController();
  List dataKota = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    muatSemuaKota(); 
  }

  Future<void> muatSemuaKota() async {
    setState(() => isLoading = true);
    try {
      final response = await http.get(Uri.parse('https://api.myquran.com/v2/sholat/kota/semua'));
      if (response.statusCode == 200) {
        List data = json.decode(response.body)['data'];
        data.sort((a, b) => a['lokasi'].compareTo(b['lokasi'])); 
        setState(() {
          dataKota = data;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Future<void> cariKota(String keyword) async {
    if (keyword.isEmpty) {
      muatSemuaKota();
      return;
    }
    setState(() => isLoading = true);
    try {
      final response = await http.get(Uri.parse('https://api.myquran.com/v2/sholat/kota/cari/$keyword'));
      if (response.statusCode == 200) {
        List data = json.decode(response.body)['data'];
        data.sort((a, b) => a['lokasi'].compareTo(b['lokasi'])); 
        setState(() {
          dataKota = data;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Future<void> lihatJadwal(String idKota, String namaKota) async {
    final now = DateTime.now();
    final url = 'https://api.myquran.com/v2/sholat/jadwal/$idKota/${now.year}/${now.month}/${now.day}';
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: Colors.teal)),
    );

    try {
      final response = await http.get(Uri.parse(url));
      Navigator.pop(context);

      if (response.statusCode == 200) {
        final dataJadwal = json.decode(response.body)['data']['jadwal'];
        showModalBottomSheet(
          context: context,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
          builder: (context) => Container(
            padding: const EdgeInsets.all(20.0),
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
              color: Colors.white,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
                const SizedBox(height: 15),
                Text('Jadwal $namaKota', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.teal)),
                Text(dataJadwal['tanggal'], style: const TextStyle(color: Colors.grey)),
                const Divider(height: 30),
                _buildJadwalRow(Icons.wb_twilight, 'Subuh', dataJadwal['subuh']),
                _buildJadwalRow(Icons.sunny, 'Dzuhur', dataJadwal['dzuhur']),
                _buildJadwalRow(Icons.wb_sunny_outlined, 'Ashar', dataJadwal['ashar']),
                _buildJadwalRow(Icons.nights_stay, 'Maghrib', dataJadwal['maghrib']),
                _buildJadwalRow(Icons.star, 'Isya', dataJadwal['isya']),
              ],
            ),
          ),
        );
      }
    } catch (e) {
      Navigator.pop(context);
    }
  }

  Widget _buildJadwalRow(IconData icon, String nama, String waktu) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.teal, size: 28),
              const SizedBox(width: 15),
              Text(nama, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
            ],
          ),
          Text(waktu, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: widget.onBack,
        ),
        title: const Text('Cari Jadwal Sholat', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        elevation: 0,
        // TAMBAHAN: Tombol Pintas ke Home
        actions: [
          IconButton(
            icon: const Icon(Icons.home, color: Colors.white, size: 26),
            onPressed: widget.onHome,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: const BoxDecoration(
              color: Colors.teal,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
            ),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Cari nama kota atau kabupaten...',
                fillColor: Colors.white,
                filled: true,
                prefixIcon: const Icon(Icons.search, color: Colors.teal),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear, color: Colors.grey),
                  onPressed: () {
                    searchController.clear();
                    muatSemuaKota();
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: cariKota,
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.teal))
                : dataKota.isEmpty
                    ? const Center(child: Text('Data tidak ditemukan.'))
                    : ListView.builder(
                        padding: const EdgeInsets.only(top: 10),
                        itemCount: dataKota.length,
                        itemBuilder: (context, index) {
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: BorderSide(color: Colors.grey.shade300)),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                              leading: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: Colors.teal.shade50, borderRadius: BorderRadius.circular(10)),
                                child: const Icon(Icons.location_city, color: Colors.teal),
                              ),
                              title: Text(dataKota[index]['lokasi'], style: const TextStyle(fontWeight: FontWeight.bold)),
                              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                              onTap: () => lihatJadwal(dataKota[index]['id'], dataKota[index]['lokasi']),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}