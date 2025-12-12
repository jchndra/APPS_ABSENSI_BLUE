import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';

class AuthService {
  // Login
  Future<Map<String, dynamic>> login(String username, String password) async {
    final url = Uri.parse('${Config.baseUrl}/login');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final err = jsonDecode(response.body);
        return {'ok': false, 'error': err['error'] ?? 'Login failed'};
      }
    } catch (e) {
      return {'ok': false, 'error': e.toString()};
    }
  }

  // UPDATE PROFILE (Revisi: Tambah parameter oldPassword)
  Future<Map<String, dynamic>> updateProfile(int userId, String fullName,
      String username, String? newPassword, String? oldPassword) async {
    final url = Uri.parse('${Config.baseUrl}/profile/update');

    // Siapkan body data dasar
    final Map<String, dynamic> data = {
      'id': userId,
      'full_name': fullName,
      'username': username,
    };

    // Jika user ingin ganti password, kirim password baru DAN lama
    if (newPassword != null && newPassword.isNotEmpty) {
      data['password'] = newPassword;
      data['old_password'] = oldPassword; // Wajib dikirim
    }

    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return responseData;
      } else {
        throw Exception(responseData['error'] ?? 'Gagal memperbarui profil');
      }
    } catch (e) {
      throw Exception('Gagal koneksi: $e');
    }
  }

  // Placeholder Logout
  Future<void> logout() async {
    // Clear session storage if needed
  }
}
