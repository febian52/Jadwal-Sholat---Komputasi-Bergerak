import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';

class ProfilPage extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onHome;

  const ProfilPage({super.key, required this.onBack, required this.onHome});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  // Variabel Data Diri (Bisa Berubah)
  String _nama = 'Rifki Febian Aldiansyah';
  String _nim = '224443042';
  String _email = 'rifkifebian2341@gmail.com';
  String _telp = '081293953582';
  String? _imagePath; // Untuk nyimpen lokasi foto dari galeri

  @override
  void initState() {
    super.initState();
    _loadProfileData(); // Tarik data yang udah disave pas halaman dibuka
  }

  // Tarik data dari memori HP
  Future<void> _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nama = prefs.getString('profil_nama') ?? _nama;
      _nim = prefs.getString('profil_nim') ?? _nim;
      _email = prefs.getString('profil_email') ?? _email;
      _telp = prefs.getString('profil_telp') ?? _telp;
      _imagePath = prefs.getString('profil_image');
    });
  }

  // Simpan data ke memori HP
  Future<void> _saveProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profil_nama', _nama);
    await prefs.setString('profil_nim', _nim);
    await prefs.setString('profil_email', _email);
    await prefs.setString('profil_telp', _telp);
    if (_imagePath != null) {
      await prefs.setString('profil_image', _imagePath!);
    }
  }

  // Fungsi Ambil Foto dari Galeri
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      setState(() {
        _imagePath = image.path;
      });
      _saveProfileData(); // Langsung save otomatis pas foto diganti
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Foto Profil Berhasil Diperbarui!'), backgroundColor: Colors.teal));
      }
    }
  }

  // Dialog Form Edit Data Diri
  void _showEditProfileDialog() {
    TextEditingController namaCtrl = TextEditingController(text: _nama);
    TextEditingController nimCtrl = TextEditingController(text: _nim);
    TextEditingController emailCtrl = TextEditingController(text: _email);
    TextEditingController telpCtrl = TextEditingController(text: _telp);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Edit Profil', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: namaCtrl, decoration: const InputDecoration(labelText: 'Nama Lengkap')),
                const SizedBox(height: 10),
                TextField(controller: nimCtrl, decoration: const InputDecoration(labelText: 'NIM')),
                const SizedBox(height: 10),
                TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
                const SizedBox(height: 10),
                TextField(controller: telpCtrl, decoration: const InputDecoration(labelText: 'No. Telpon')),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
              onPressed: () {
                setState(() {
                  _nama = namaCtrl.text;
                  _nim = nimCtrl.text;
                  _email = emailCtrl.text;
                  _telp = telpCtrl.text;
                });
                _saveProfileData();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil Berhasil Disimpan!'), backgroundColor: Colors.teal));
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  // Fungsi Zoom Foto
  void _showFullProfilePicture(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Hero(
                tag: 'profile_pic',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: InteractiveViewer(
                    child: _imagePath != null
                        ? Image.file(File(_imagePath!), fit: BoxFit.cover)
                        : Image.asset('assets/rifki.jpg', fit: BoxFit.cover),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              IconButton(
                icon: const Icon(Icons.cancel, color: Colors.white, size: 40),
                onPressed: () => Navigator.of(context).pop(),
              )
            ],
          ),
        );
      },
    );
  }

  // Pilihan Klik Foto (Mau Zoom atau Ganti)
  void _onProfilePicTapped() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.fullscreen, color: Colors.teal),
                title: const Text('Lihat Foto Penuh'),
                onTap: () {
                  Navigator.pop(context);
                  _showFullProfilePicture(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.teal),
                title: const Text('Ganti Foto dari Galeri'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showPersonalInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.perm_identity, color: Colors.teal, size: 28),
                  SizedBox(width: 10),
                  Text('Informasi Pribadi', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal, fontSize: 20)),
                ],
              ),
              // Tombol Ngedit langsung di dalam Dialog Info Pribadi
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.orange),
                onPressed: () {
                  Navigator.pop(context); // Tutup info, buka form edit
                  _showEditProfileDialog();
                },
              )
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDialogRow(Icons.person, 'Nama Lengkap', _nama),
                _buildDialogRow(Icons.email, 'Email', _email),
                _buildDialogRow(Icons.phone, 'No. Telpon', _telp),
                _buildDialogRow(Icons.fitness_center, 'Hobby', 'Gym'),
                _buildDialogRow(Icons.school, 'Kampus', 'Polman Bandung'),
                _buildDialogRow(Icons.engineering, 'Jurusan', 'Automation Engineering'),
                _buildDialogRow(Icons.computer, 'Program Studi', 'Teknologi Rekayasa Informatika Industri'),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Tutup', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDialogRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.teal.shade50, shape: BoxShape.circle),
            child: Icon(icon, size: 20, color: Colors.teal),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      extendBodyBehindAppBar: true, 
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: widget.onBack,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home, color: Colors.white, size: 26),
            onPressed: widget.onHome,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          Container(
            height: 280,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.teal.shade900, Colors.teal.shade400],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(50), bottomRight: Radius.circular(50)),
              boxShadow: [BoxShadow(color: Colors.teal.shade900.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 5))],
            ),
          ),
          
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const Text('Profil Saya', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.5)),
                  const SizedBox(height: 30),
                  
                  Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 70, left: 20, right: 20, bottom: 20),
                        padding: const EdgeInsets.only(top: 90, left: 20, right: 20, bottom: 25),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, 10))],
                        ),
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: () => _showPersonalInfoDialog(context),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _nama,
                                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.teal),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    'NIM: $_nim',
                                    style: TextStyle(fontSize: 16, color: Colors.teal.shade700, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                                  ),
                                  const SizedBox(height: 5),
                                  // Petunjuk kalau ini bisa di-klik
                                  Text(
                                    '(Klik untuk lihat/edit info pribadi)',
                                    style: TextStyle(fontSize: 11, color: Colors.grey.shade400, fontStyle: FontStyle.italic),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 35),
                            
                            _buildSocialBox(context, 'assets/instagram.jpg', 'Instagram', '@rifkifbian', url: 'https://instagram.com/rifkifbian'),
                            _buildSocialBox(context, 'assets/tiktok.jpg', 'TikTok', '@rifkifbian', url: 'https://tiktok.com/@rifkifbian'),
                            _buildSocialBox(context, 'assets/linkedin.jpg', 'LinkedIn', _nama, url: 'https://www.linkedin.com/in/rifki-febian-aldiansyah-200454373'),
                            _buildSocialBox(context, 'assets/github.jpg', 'GitHub', 'https://github.com/febian52', url: 'https://github.com/febian52'),
                          ],
                        ),
                      ),
                      
                      // BAGIAN FOTO PROFIL DENGAN ICON KAMERA KECIL
                      Positioned(
                        top: 0,
                        child: GestureDetector(
                          onTap: _onProfilePicTapped,
                          child: Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              Hero(
                                tag: 'profile_pic',
                                child: Container(
                                  padding: const EdgeInsets.all(6), 
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [BoxShadow(color: Colors.teal.withOpacity(0.3), blurRadius: 15, spreadRadius: 5, offset: const Offset(0, 5))],
                                  ),
                                  child: CircleAvatar(
                                    radius: 65, 
                                    backgroundColor: Colors.grey.shade200,
                                    backgroundImage: _imagePath != null 
                                        ? FileImage(File(_imagePath!)) as ImageProvider 
                                        : const AssetImage('assets/rifki.jpg'),
                                  ),
                                ),
                              ),
                              Container(
                                margin: const EdgeInsets.only(bottom: 5, right: 5),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(color: Colors.orange, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                                child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                              )
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ClipOval(
                          child: Image.asset('assets/logo_polman.jpg', width: 65, height: 65, fit: BoxFit.cover),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Politeknik Manufaktur Bandung',
                          style: TextStyle(fontSize: 13, color: Colors.blueGrey, fontWeight: FontWeight.w800, letterSpacing: 1.0),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30), 
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialBox(BuildContext context, String assetPath, String title, String subtitle, {String? url}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.teal.shade100, width: 1.5),
      ),
      child: Material(
        color: Colors.transparent, 
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            if (url != null) {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  title: const Text('Konfirmasi Buka', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal)),
                  content: Text('Buka halaman $title $_nama?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal', style: TextStyle(color: Colors.grey))),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                      onPressed: () async {
                        Navigator.pop(context); 
                        final uri = Uri.parse(url);
                        try {
                          await launchUrl(uri, mode: LaunchMode.externalApplication);
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Gagal membuka aplikasi luar.'), backgroundColor: Colors.redAccent),
                            );
                          }
                        }
                      },
                      child: const Text('Ya, Buka'),
                    ),
                  ],
                ),
              );
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(assetPath, width: 45, height: 45, fit: BoxFit.cover),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: TextStyle(fontSize: 13, color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(subtitle, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.black87)),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }
}