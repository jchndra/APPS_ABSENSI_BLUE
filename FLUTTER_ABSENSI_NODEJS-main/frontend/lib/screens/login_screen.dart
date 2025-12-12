import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  LoginScreenState createState() => LoginScreenState();
}

class LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controller untuk input
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _passController = TextEditingController();

  bool _isLoading = false;
  bool _isObscure = true; // Status sembunyi/lihat password

  final AuthService _authService = AuthService();

  @override
  void dispose() {
    _userController.dispose();
    _passController.dispose();
    super.dispose();
  }

  void _login() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      // Simulasi delay sedikit agar terasa prosesnya
      await Future.delayed(const Duration(seconds: 1));

      if (!mounted) return;

      try {
        final resp = await _authService.login(
            _userController.text.trim(), _passController.text);

        if (resp['ok'] == true) {
          if (!mounted) return;
          // Pindah ke Dashboard dan bawa data user
          Navigator.pushReplacementNamed(
            context,
            '/main',
            arguments: resp['user'] ?? resp,
          );
        } else {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(
                    'Login gagal: ${resp['error'] ?? 'Cek username/password'}'),
                backgroundColor: Colors.redAccent),
          );
        }
      } catch (err) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Koneksi Error: ${err.toString()}'),
              backgroundColor: Colors.red),
        );
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Ambil ukuran layar untuk responsivitas
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        child: Column(
          children: [
            // --- 1. HEADER GRADIENT BESAR ---
            Stack(
              alignment: Alignment.center,
              children: [
                // Background Biru Melengkung
                Container(
                  height: size.height * 0.45, // Tinggi 45% layar
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Colors.blue.shade900, Colors.blue.shade500],
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(60),
                      bottomRight: Radius.circular(60),
                    ),
                  ),
                ),

                // Logo & Judul Aplikasi
                Positioned(
                  top: size.height * 0.12,
                  child: Column(
                    children: const [
                      Icon(Icons.verified_user_rounded,
                          size: 80, color: Colors.white),
                      SizedBox(height: 15),
                      Text(
                        "ABSENSI KLUB",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 2,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        "Administrator Area",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // --- 2. FORM LOGIN (CARD MELAYANG) ---
            Transform.translate(
              offset:
                  const Offset(0, -60), // Tarik kartu ke atas (overlap header)
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(30),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Center(
                            child: Text(
                              "Apps Login",
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87),
                            ),
                          ),
                          const SizedBox(height: 25),

                          // INPUT USERNAME
                          TextFormField(
                            controller: _userController,
                            decoration: InputDecoration(
                              labelText: 'Username',
                              prefixIcon: Icon(Icons.person_outline,
                                  color: Colors.blue.shade800),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty)
                                return 'Username wajib diisi';
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          // INPUT PASSWORD (DENGAN FITUR INTIP)
                          TextFormField(
                            controller: _passController,
                            obscureText: _isObscure, // Bisa diintip
                            decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon: Icon(Icons.lock_outline,
                                  color: Colors.blue.shade800),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10)),
                              // Ikon Mata (Toggle)
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _isObscure
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: Colors.grey,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isObscure = !_isObscure;
                                  });
                                },
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty)
                                return 'Password wajib diisi';
                              return null;
                            },
                          ),

                          const SizedBox(height: 30),

                          // TOMBOL LOGIN
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _login,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue.shade800,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                                elevation: 5,
                              ),
                              child: _isLoading
                                  ? const CircularProgressIndicator(
                                      color: Colors.white)
                                  : const Text(
                                      'MASUK',
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // --- 3. FOOTER (COPYRIGHT BIRU) ---
            const SizedBox(height: 10),
            Text(
              "© 2025 Absensi Klub. Developed by Team 06.",
              // UBAH WARNA DI SINI:
              style: TextStyle(
                  color: Colors.blue.shade800,
                  fontWeight: FontWeight.bold,
                  fontSize: 12),
            ),
            const SizedBox(height: 5),
            Text(
              "Ver 2.0.0",
              style: TextStyle(
                  color: const Color.fromARGB(255, 21, 101, 192), fontSize: 10),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
