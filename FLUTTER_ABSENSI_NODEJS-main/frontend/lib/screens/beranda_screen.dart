import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
// import '../main.dart'; // Hapus jika tidak dipakai
import '../services/club_settings_service.dart';
import '../services/member_service.dart';
import '../services/attendance_service.dart';
import '../models/attendance_record.dart';

class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  final ClubSettingsService _settingsService = ClubSettingsService();
  final MemberService _memberService = MemberService();
  final AttendanceService _attendanceService = AttendanceService();

  String _clubName = "Memuat...";
  late Future<int> _totalMembersFuture;
  late Future<List<AttendanceRecord>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _totalMembersFuture = Future.value(0);
    _historyFuture = Future.value([]);
    _loadData();
  }

  void _loadData() async {
    final name = await _settingsService.getClubName();
    if (!mounted) return;

    setState(() {
      _clubName = name;
      _totalMembersFuture = _memberService.getMembers().then(
            (list) => list.length,
          );
      _historyFuture = _attendanceService.getAttendanceHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Format Tanggal Hari Ini (Bahasa Indonesia/Default)
    final String todayDate =
        DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(DateTime.now());

    return Scaffold(
      backgroundColor: Colors.grey[100], // Background abu muda
      body: Column(
        children: [
          // --- 1. HEADER GRADIENT BIRU ---
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 50, 20, 30),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.blue.shade900, Colors.blue.shade500],
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Selamat Datang,",
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 5),
                const Text(
                  "Admin Klub",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.calendar_today,
                          color: Colors.white, size: 14),
                      const SizedBox(width: 8),
                      Text(
                        todayDate,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // --- 2. KONTEN (STATISTIK & HISTORY) ---
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- KARTU STATISTIK ---
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          icon: Icons.verified_user,
                          color: Colors.blueAccent,
                          title: "Nama Klub",
                          value: _clubName,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: FutureBuilder<int>(
                          future: _totalMembersFuture,
                          builder: (context, snapshot) {
                            return _buildStatCard(
                              icon: Icons.people,
                              color: Colors.orange,
                              title: "Total Anggota",
                              value: snapshot.hasData
                                  ? "${snapshot.data} Orang"
                                  : "...",
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  // --- LABEL AKTIVITAS ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Aktivitas Terakhir",
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[900]),
                      ),
                      Icon(Icons.history, color: Colors.blue[300]),
                    ],
                  ),
                  const SizedBox(height: 15),

                  // --- LIST AKTIVITAS ---
                  FutureBuilder<List<AttendanceRecord>>(
                    future: _historyFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return _buildEmptyState();
                      }

                      // Ambil 5 data terbaru saja agar tidak kepanjangan di beranda
                      final recentList = snapshot.data!.take(5).toList();

                      return ListView.separated(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: recentList.length,
                        separatorBuilder: (c, i) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final record = recentList[index];
                          final dateStr =
                              DateFormat('dd MMM yyyy').format(record.date);
                          final count = record.presentMemberIds.length;

                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(15),
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.grey.withOpacity(0.1),
                                    blurRadius: 5,
                                    offset: const Offset(0, 3)),
                              ],
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 8),
                              leading: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.check_circle,
                                    color: Colors.green),
                              ),
                              title: Text(
                                "Absensi Harian",
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(dateStr),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: Colors.blue[50],
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  "$count Hadir",
                                  style: TextStyle(
                                      color: Colors.blue[800],
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget Kartu Statistik Kecil
  Widget _buildStatCard(
      {required IconData icon,
      required Color color,
      required String title,
      required String value}) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 15),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Icon(Icons.history_toggle_off, size: 40, color: Colors.grey[300]),
          const SizedBox(height: 10),
          Text("Belum ada aktivitas absensi",
              style: TextStyle(color: Colors.grey[500])),
        ],
      ),
    );
  }
}
