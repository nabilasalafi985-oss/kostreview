import 'package:flutter/material.dart';

import 'login_screen.dart';
import 'register_screen.dart';

class RoleLoginScreen extends StatelessWidget {
  const RoleLoginScreen({super.key});

  void _openLogin({
    required BuildContext context,
    required String role,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LoginScreen(expectedRole: role),
      ),
    );
  }

  void _openRegister({
    required BuildContext context,
    required String role,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RegisterScreen(initialRole: role),
      ),
    );
  }

  Widget _roleCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: const Color(0xFFE2E8F0),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                icon,
                color: const Color(0xFF2563EB),
                size: 32,
              ),
            ),
            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 18,
        bottom: 12,
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: Color(0xFF0F172A),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 30),

            Container(
              width: 96,
              height: 96,
              margin: const EdgeInsets.only(bottom: 28),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Icon(
                Icons.home_work_outlined,
                size: 56,
                color: Color(0xFF2563EB),
              ),
            ),

            const Text(
              'KostReview',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 8),

            const Text(
              'Pilih jenis akun untuk masuk atau membuat akun baru.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 28),

            _sectionTitle('Masuk Akun'),

            _roleCard(
              icon: Icons.school_outlined,
              title: 'Login Mahasiswa',
              subtitle: 'Cari kost, simpan favorite, dan beri review.',
              onTap: () {
                _openLogin(
                  context: context,
                  role: 'mahasiswa',
                );
              },
            ),

            _roleCard(
              icon: Icons.manage_accounts_outlined,
              title: 'Login Pemilik Kost',
              subtitle: 'Kelola data kost dan upload foto kost.',
              onTap: () {
                _openLogin(
                  context: context,
                  role: 'pemilik',
                );
              },
            ),

            _sectionTitle('Belum Punya Akun?'),

            _roleCard(
              icon: Icons.person_add_alt_1_outlined,
              title: 'Daftar Mahasiswa',
              subtitle: 'Buat akun untuk mencari dan mereview kost.',
              onTap: () {
                _openRegister(
                  context: context,
                  role: 'mahasiswa',
                );
              },
            ),

            _roleCard(
              icon: Icons.add_home_outlined,
              title: 'Daftar Pemilik Kost',
              subtitle: 'Buat akun untuk mendaftarkan kost kamu.',
              onTap: () {
                _openRegister(
                  context: context,
                  role: 'pemilik',
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}