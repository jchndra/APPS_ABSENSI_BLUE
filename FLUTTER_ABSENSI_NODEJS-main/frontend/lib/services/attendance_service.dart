import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/attendance_record.dart';
import '../config.dart';

class AttendanceService {
  static const _baseUrl = 'http://localhost:3000/api';

  // Helper function untuk format tanggal yang konsisten tanpa timezone
  String _formatDateAsYYYYMMDD(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // --- FUNGSI Mendapatkan Alamat dari Koordinat DIHAPUS ---
  // Future<String> getAddressFromCoordinates(double? lat, double? lon) async { ... }

  /// Menyimpan data absensi
  Future<void> saveAttendance(
      DateTime date, List<String> presentMemberIds) async {
    final url = Uri.parse('$_baseUrl/attendance');
    final dateStr = _formatDateAsYYYYMMDD(date);
    final resp = await http.post(url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(
            {'date': dateStr, 'presentMemberIds': presentMemberIds}));
    if (resp.statusCode != 201) {
      throw Exception(
          'Failed to save attendance: ${resp.statusCode} ${resp.body}');
    }
  }

  /// Mengambil riwayat absensi (dimodifikasi untuk hapus logic lokasi)
  Future<List<AttendanceRecord>> getAttendanceHistory() async {
    final url = Uri.parse('$_baseUrl/attendance');
    final resp = await http.get(url);
    if (resp.statusCode != 200) {
      print('[ERROR] Failed to get attendance history: ${resp.statusCode}');
      return [];
    }

    print('[DEBUG] Response body: ${resp.body}');
    final data = jsonDecode(resp.body) as List<dynamic>;
    print('[DEBUG] Total records from server: ${data.length}');

    // Map into AttendanceRecord using model's fromJson which handles member details
    final history = data
        .map((e) => AttendanceRecord.fromJson(e as Map<String, dynamic>))
        .toList();

    print('[DEBUG] Parsed records:');
    for (var record in history) {
      print(
          '[DEBUG] - Date: ${record.date}, Members: ${record.presentMemberIds}');
    }

    history.sort((a, b) => b.date.compareTo(a.date));
    return history;
  }

  /// FUNGSI UNTUK HAPUS RIWAYAT (tetap)
  Future<void> deleteAttendanceRecord(DateTime date) async {
    final dateStr = _formatDateAsYYYYMMDD(date);
    final url = Uri.parse('$_baseUrl/attendance/$dateStr');
    final resp = await http.delete(url);
    if (resp.statusCode == 404) {
      throw Exception('Riwayat absensi tidak ditemukan untuk tanggal ini');
    }
    if (resp.statusCode != 200) {
      try {
        final errorBody = jsonDecode(resp.body);
        throw Exception(
            'Gagal menghapus absensi: ${errorBody['error'] ?? resp.statusCode}');
      } catch (e) {
        throw Exception('Gagal menghapus absensi: ${resp.statusCode}');
      }
    }
  }

  /// FUNGSI Memperbarui Record Absensi (dimodifikasi untuk hapus logic lokasi)
  Future<void> updateAttendanceRecord(AttendanceRecord updatedRecord) async {
    final dateStr = _formatDateAsYYYYMMDD(updatedRecord.date);
    final url = Uri.parse('$_baseUrl/attendance/$dateStr');
    final resp = await http.put(url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'presentMemberIds': updatedRecord.presentMemberIds}));
    if (resp.statusCode != 200) {
      throw Exception('Failed to update attendance: ${resp.statusCode}');
    }
  }
}
