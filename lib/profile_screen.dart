import 'package:flutter/material.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Profil Pengguna',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Bagian Foto & Nama Pengguna
            Center(
              child: Column(
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      shape: BoxShape.circle,
                      border:
                          Border.all(color: const Color(0xFF0F766E), width: 2),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.person_rounded,
                        color: Color(0xFF0F766E),
                        size: 48,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Yusar', // Menggunakan nama panggilan Yusar
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'yusar@duitkita.app',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Daftar Menu Profil
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  _buildProfileMenuItem(
                    icon: Icons.person_outline_rounded,
                    title: 'Informasi Akun',
                    onTap: () {
                      _showSnackBar(context, 'Fitur Informasi Akun dibuka');
                    },
                  ),
                  _buildDivider(),
                  _buildProfileMenuItem(
                    icon: Icons.settings_outlined,
                    title: 'Pengaturan Aplikasi',
                    onTap: () {
                      _showSnackBar(
                          context, 'Fitur Pengaturan Aplikasi dibuka');
                    },
                  ),
                  _buildDivider(),
                  _buildProfileMenuItem(
                    icon: Icons.notifications_none_rounded,
                    title: 'Notifikasi',
                    onTap: () {
                      _showSnackBar(context, 'Fitur Notifikasi dibuka');
                    },
                  ),
                  _buildDivider(),
                  _buildProfileMenuItem(
                    icon: Icons.lock_outline_rounded,
                    title: 'Keamanan',
                    onTap: () {
                      _showSnackBar(context, 'Fitur Keamanan dibuka');
                    },
                  ),
                  _buildDivider(),
                  _buildProfileMenuItem(
                    icon: Icons.help_outline_rounded,
                    title: 'Bantuan',
                    onTap: () {
                      _showSnackBar(context, 'Fitur Bantuan dibuka');
                    },
                  ),
                  _buildDivider(),
                  _buildProfileMenuItem(
                    icon: Icons.logout_rounded,
                    title: 'Keluar',
                    isLogout: true,
                    onTap: () {
                      _showLogoutDialog(context);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isLogout = false,
  }) {
    final color = isLogout ? const Color(0xFFEF4444) : const Color(0xFF1E293B);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color:
                  isLogout ? const Color(0xFFEF4444) : const Color(0xFF94A3B8),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      thickness: 1,
      color: Color(0xFFF1F5F9),
      indent: 52,
      endIndent: 16,
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF0F766E),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Keluar Akun',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        content:
            const Text('Apakah kamu yakin ingin keluar dari akun DuitKita?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                const Text('Batal', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            onPressed: () {
              // Tutup dialog konfirmasi
              Navigator.pop(context);

              // Berpindah mulus ke Login / Splash Screen dan hapus riwayat dashboard
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Keluar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
