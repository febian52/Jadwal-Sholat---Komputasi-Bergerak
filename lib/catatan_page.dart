import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'db_helper.dart';

class CatatanPage extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onHome; // TAMBAHAN: Menerima fungsi onHome

  const CatatanPage({super.key, required this.onBack, required this.onHome});

  @override
  State<CatatanPage> createState() => _CatatanPageState();
}

class _CatatanPageState extends State<CatatanPage> {
  final DBHelper _dbHelper = DBHelper();
  
  List<Map<String, dynamic>> _jurnalList = [];
  List<Map<String, dynamic>> _filteredJurnalList = [];

  final TextEditingController _tanggalController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  
  String? _selectedWaktu;
  String? _selectedStatus;

  final List<String> _waktuSholat = ['Subuh', 'Dzuhur', 'Ashar', 'Maghrib', 'Isya'];
  final List<String> _statusIbadah = ['Berjamaah di Masjid', 'Munfarid (Sendiri)'];

  @override
  void initState() {
    super.initState();
    _refreshJurnal();
  }

  void _refreshJurnal() async {
    final data = await _dbHelper.queryAll();
    setState(() {
      _jurnalList = data;
      _filteredJurnalList = data; 
    });
  }

  void _runFilter(String enteredKeyword) {
    List<Map<String, dynamic>> results = [];
    if (enteredKeyword.isEmpty) {
      results = _jurnalList; 
    } else {
      results = _jurnalList
          .where((jurnal) =>
              jurnal['waktu'].toLowerCase().contains(enteredKeyword.toLowerCase()) ||
              jurnal['tanggal'].toLowerCase().contains(enteredKeyword.toLowerCase()) ||
              jurnal['status'].toLowerCase().contains(enteredKeyword.toLowerCase()))
          .toList();
    }
    setState(() {
      _filteredJurnalList = results;
    });
  }

  Future<void> _pilihTanggal(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.teal, 
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _tanggalController.text = DateFormat('dd MMMM yyyy').format(picked);
      });
    }
  }

  void _showForm(int? id) async {
    if (id != null) {
      final existingData = _jurnalList.firstWhere((element) => element['id'] == id);
      _tanggalController.text = existingData['tanggal'];
      _selectedWaktu = existingData['waktu'];
      _selectedStatus = existingData['status'];
    } else {
      _tanggalController.text = DateFormat('dd MMMM yyyy').format(DateTime.now());
      _selectedWaktu = null;
      _selectedStatus = null;
    }

    showModalBottomSheet(
      context: context,
      elevation: 5,
      isScrollControlled: true,
      backgroundColor: Colors.transparent, 
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        padding: EdgeInsets.only(
          top: 25, left: 24, right: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 25,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 50, height: 5,
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              id == null ? "Tambah Jurnal Ibadah" : "Edit Jurnal Ibadah", 
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.teal.shade900),
            ),
            const SizedBox(height: 25),

            TextFormField(
              controller: _tanggalController,
              readOnly: true, 
              onTap: () => _pilihTanggal(context),
              decoration: InputDecoration(
                labelText: 'Tanggal',
                prefixIcon: const Icon(Icons.calendar_month, color: Colors.teal),
                suffixIcon: const Icon(Icons.arrow_drop_down, color: Colors.grey),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15), 
                  borderSide: const BorderSide(color: Colors.teal, width: 2)
                ),
              ),
            ),
            const SizedBox(height: 15),

            DropdownButtonFormField<String>(
              value: _selectedWaktu,
              decoration: InputDecoration(
                labelText: 'Waktu Sholat',
                prefixIcon: const Icon(Icons.access_time_filled, color: Colors.teal),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
              ),
              items: _waktuSholat.map((String value) {
                return DropdownMenuItem<String>(value: value, child: Text(value));
              }).toList(),
              onChanged: (newValue) {
                setState(() => _selectedWaktu = newValue);
              },
            ),
            const SizedBox(height: 15),

            DropdownButtonFormField<String>(
              value: _selectedStatus,
              decoration: InputDecoration(
                labelText: 'Status',
                prefixIcon: const Icon(Icons.people_alt, color: Colors.teal),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
              ),
              items: _statusIbadah.map((String value) {
                return DropdownMenuItem<String>(value: value, child: Text(value));
              }).toList(),
              onChanged: (newValue) {
                setState(() => _selectedStatus = newValue);
              },
            ),
            const SizedBox(height: 25),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                minimumSize: const Size.fromHeight(50)
              ),
              onPressed: () async {
                if (_selectedWaktu == null || _selectedStatus == null) {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        title: const Row(
                          children: [
                            Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
                            SizedBox(width: 10),
                            Text("Data Belum Lengkap", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          ],
                        ),
                        content: const Text("Silakan pilih Waktu Sholat dan Status terlebih dahulu sebelum menyimpan."),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop(); 
                            },
                            child: const Text("OK, Mengerti", style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      );
                    },
                  );
                  return; 
                }

                if (id == null) {
                  await _dbHelper.insert({
                    'tanggal': _tanggalController.text,
                    'waktu': _selectedWaktu,
                    'status': _selectedStatus,
                  });
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Catatan berhasil ditambahkan!'), 
                        backgroundColor: Colors.teal,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                } else {
                  await _dbHelper.update({
                    'id': id,
                    'tanggal': _tanggalController.text,
                    'waktu': _selectedWaktu,
                    'status': _selectedStatus,
                  });
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Catatan berhasil diperbarui!'), 
                        backgroundColor: Colors.teal,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                }
                
                if (!mounted) return;
                Navigator.of(context).pop();
                _refreshJurnal();
              },
              child: Text(id == null ? 'Simpan Catatan' : 'Update Catatan', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            )
          ],
        ),
      ),
    );
  }

  void _deleteItem(int id) async {
    await _dbHelper.delete(id);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Catatan berhasil dihapus'), 
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      )
    );
    _refreshJurnal();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: widget.onBack,
        ),
        title: const Text(
          'Jurnal Ibadah', 
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 22)
        ),
        backgroundColor: Colors.teal, 
        centerTitle: false,
        elevation: 0,
        // TAMBAHAN: Tombol Pintas ke Home
        actions: [
          IconButton(
            icon: const Icon(Icons.home, color: Colors.white, size: 26),
            onPressed: widget.onHome,
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(80.0), 
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 5.0, 16.0, 20.0),
            child: Container(
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(50.0), 
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => _runFilter(value),
                textAlignVertical: TextAlignVertical.center,
                decoration: InputDecoration(
                  hintText: 'Cari catatan ibadah...',
                  hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 15),
                  prefixIcon: const Icon(Icons.search, color: Colors.teal),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: () {
                      _searchController.clear();
                      _runFilter('');
                      FocusScope.of(context).unfocus(); 
                    },
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                ),
              ),
            ),
          ),
        ),
      ),
      body: _filteredJurnalList.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 15),
                  Text("Catatan ibadah tidak ditemukan.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade500, fontSize: 16)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              itemCount: _filteredJurnalList.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    leading: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.teal.shade50, shape: BoxShape.circle),
                      child: const Icon(Icons.book, color: Colors.teal),
                    ),
                    title: Text(
                      "${_filteredJurnalList[index]['waktu']} - ${_filteredJurnalList[index]['tanggal']}",
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal.shade900),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text("Status: ${_filteredJurnalList[index]['status']}", style: TextStyle(color: Colors.grey.shade600)),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          
                          icon: const Icon(Icons.edit_note, color: Colors.orange, size: 28),
                          onPressed: () => _showForm(_filteredJurnalList[index]['id']),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red, size: 26),
                          onPressed: () => _deleteItem(_filteredJurnalList[index]['id']),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.teal, 
        onPressed: () => _showForm(null),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Catat Ibadah", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}