import 'package:flutter/material.dart';
// Import halaman-halaman yang dibutuhkan
import 'member_list_screen.dart';
import 'attendance_screen.dart';
import 'attendance_history_screen.dart';
import 'report_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Grid Menu Items
    final List<Map<String, dynamic>> menuItems = [
      {
        'title': 'Daftar Anggota',
        'subtitle': 'Kelola data anggota',
        'icon': Icons.people_alt_rounded,
        'color': Colors.lightBlueAccent.shade700,
        'page': const MemberListScreen(),
        'routeName': '/members',
      },
      {
        'title': 'Ambil Absensi',
        'subtitle': 'Catat kehadiran',
        'icon': Icons.check_circle_outline_rounded,
        'color': Colors.greenAccent.shade700,
        'page': const AttendanceScreen(),
        'routeName': '/attendance',
      },
      {
        'title': 'Riwayat Absensi',
        'subtitle': 'Lihat log kehadiran',
        'icon': Icons.history_rounded,
        'color': Colors.orangeAccent.shade700,
        'page': const AttendanceHistoryScreen(),
        'routeName': '/history',
      },
      {
        'title': 'Laporan Kehadiran',
        'subtitle': 'Statistik & Grafik',
        'icon': Icons.bar_chart_rounded,
        'color': Colors.pinkAccent.shade400,
        'page': const ReportScreen(),
        'routeName': '/report',
      },
    ];

    return Scaffold(
      backgroundColor: Colors.grey[100], // Background konsisten
      body: Column(
        children: [
          // --- HEADER DASHBOARD ---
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      "Menu Utama",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 5),
                    Text(
                      "Pilih menu untuk memulai",
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child:
                      const Icon(Icons.grid_view_rounded, color: Colors.white),
                )
              ],
            ),
          ),

          // --- GRID MENU ---
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // 2 Kolom
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                childAspectRatio: 0.9, // Agar kartu agak tinggi sedikit
              ),
              itemCount: menuItems.length,
              itemBuilder: (context, index) {
                final item = menuItems[index];
                return _buildDashboardItem(
                  context,
                  icon: item['icon'],
                  label: item['title'],
                  subtitle: item['subtitle'],
                  color: item['color'],
                  page: item['page'],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String subtitle,
    required Color color,
    required Widget page,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => page),
            );
          },
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                // Icon dengan Background Lingkaran Lembut
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 32, color: color),
                ),
                const SizedBox(height: 15),
                // Judul Menu
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 5),
                // Subjudul (Deskripsi Singkat)
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[500],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
