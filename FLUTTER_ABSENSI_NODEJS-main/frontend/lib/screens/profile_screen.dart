import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../config.dart';
import 'login_screen.dart';
// Import Dashboard agar bisa diarahkan kembali jika perlu (opsional)
// import 'dashboard_screen.dart';

class ProfileScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const ProfileScreen({Key? key, required this.userData}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  // --- LOGIKA UTAMA (SAMA SEPERTI SEBELUMNYA) ---

  void _showEditProfileDialog() {
    final TextEditingController nameCtrl =
        TextEditingController(text: widget.userData['full_name']);
    final TextEditingController userCtrl =
        TextEditingController(text: widget.userData['username']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Data Diri"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                    labelText: "Nama Lengkap",
                    prefixIcon: Icon(Icons.badge_outlined))),
            const SizedBox(height: 15),
            TextField(
                controller: userCtrl,
                decoration: const InputDecoration(
                    labelText: "Username",
                    prefixIcon: Icon(Icons.person_outline))),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal")),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _performUpdate(nameCtrl.text, userCtrl.text, null, null);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
            child: const Text("Simpan", style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  void _showChangePasswordDialog() {
    final TextEditingController oldPassCtrl = TextEditingController();
    final TextEditingController newPassCtrl = TextEditingController();
    final TextEditingController confirmPassCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Keamanan Akun"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: oldPassCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                      labelText: "Password Lama",
                      prefixIcon: Icon(Icons.lock_open))),
              const SizedBox(height: 10),
              TextField(
                  controller: newPassCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                      labelText: "Password Baru",
                      prefixIcon: Icon(Icons.lock))),
              const SizedBox(height: 10),
              TextField(
                  controller: confirmPassCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                      labelText: "Ulangi Password Baru",
                      prefixIcon: Icon(Icons.check_circle_outline))),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal")),
          ElevatedButton(
            onPressed: () async {
              if (newPassCtrl.text.isEmpty || oldPassCtrl.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text("Harap isi semua kolom password"),
                    backgroundColor: Colors.red));
                return;
              }
              if (newPassCtrl.text != confirmPassCtrl.text) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text("Konfirmasi password tidak cocok!"),
                    backgroundColor: Colors.red));
                return;
              }
              Navigator.pop(context);
              await _performUpdate(
                  widget.userData['full_name'],
                  widget.userData['username'],
                  newPassCtrl.text,
                  oldPassCtrl.text);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text("Ubah Password",
                style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  Future<void> _performUpdate(
      String name, String username, String? newPass, String? oldPass) async {
    setState(() => _isLoading = true);
    try {
      final result = await _authService.updateProfile(
          widget.userData['id'], name, username, newPass, oldPass);
      if (result['ok'] == true) {
        setState(() {
          widget.userData['full_name'] = result['user']['full_name'];
          widget.userData['username'] = result['user']['username'];
        });
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text("Berhasil diperbarui!"),
            backgroundColor: Colors.green));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Gagal: ${e.toString().replaceAll("Exception:", "")}"),
          backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false);
            },
            child: const Text('Keluar',
                style:
                    TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showAboutApp() {
    showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.verified_user, size: 60, color: Colors.blue),
                    SizedBox(height: 15),
                    Text('Absensi Klub App',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18)),
                    Text('Versi 2.0.0', style: TextStyle(color: Colors.grey)),
                    SizedBox(height: 15),
                    Text(
                        'Aplikasi ini dibuat untuk memenuhi Tugas Mata Kuliah Mobile Programming II.',
                        textAlign: TextAlign.center),
                  ],
                ),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Tutup'))
                ]));
  }

  ImageProvider? getImageProvider() {
    if (widget.userData['profile_picture'] != null &&
        widget.userData['profile_picture'].toString().isNotEmpty) {
      final String baseUrl = Config.baseUrl.replaceAll('/api', '');
      return NetworkImage('$baseUrl/${widget.userData['profile_picture']}');
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        child: Column(
          children: [
            // --- HEADER BERWARNA (Tanpa Tombol Panah) ---
            Stack(
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.none,
              children: [
                Container(
                  height:
                      200, // Sedikit dikurangi tingginya karena tidak ada tombol back
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Colors.blue.shade900, Colors.blue.shade500],
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(40),
                      bottomRight: Radius.circular(40),
                    ),
                  ),
                  // PENTING: IconButton (Panah) sudah DIHAPUS dari sini
                ),

                // FOTO PROFIL
                Positioned(
                  bottom: -50,
                  child: Container(
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 5))
                        ]),
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.grey[200],
                      backgroundImage: getImageProvider(),
                      child: widget.userData['profile_picture'] == null
                          ? Icon(Icons.person,
                              size: 60, color: Colors.blue.shade300)
                          : null,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 60),

            // --- NAMA & USERNAME ---
            Text(
              widget.userData['full_name'] ?? "Admin",
              style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87),
            ),
            const SizedBox(height: 4),
            Text(
              "@${widget.userData['username']}",
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),

            const SizedBox(height: 30),

            // --- MENU CARD ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                color: Colors.white,
                child: Column(
                  children: [
                    _buildMenuTile(
                      icon: Icons.person_outline,
                      iconColor: Colors.blue,
                      title: "Edit Profil",
                      subtitle: "Ubah nama & username",
                      onTap: _showEditProfileDialog,
                    ),
                    const Divider(height: 1, indent: 70),
                    _buildMenuTile(
                      icon: Icons.lock_outline,
                      iconColor: Colors.orange,
                      title: "Ganti Password",
                      subtitle: "Perbarui kata sandi",
                      onTap: _showChangePasswordDialog,
                    ),
                    const Divider(height: 1, indent: 70),
                    _buildMenuTile(
                      icon: Icons.info_outline,
                      iconColor: Colors.purple,
                      title: "Tentang Aplikasi",
                      subtitle: "Versi & Informasi",
                      onTap: _showAboutApp,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // --- TOMBOL LOGOUT ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                color: Colors.red.shade50,
                child: InkWell(
                  onTap: _handleLogout,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.logout, color: Colors.red.shade700),
                        const SizedBox(width: 10),
                        Text(
                          "Keluar Aplikasi",
                          style: TextStyle(
                              color: Colors.red.shade700,
                              fontWeight: FontWeight.bold,
                              fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor, size: 24),
      ),
      title: Text(title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      subtitle: Text(subtitle,
          style: const TextStyle(fontSize: 12, color: Colors.grey)),
      trailing:
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: onTap,
    );
  }
}
