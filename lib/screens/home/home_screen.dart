import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/kost_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/kost_provider.dart';
import '../../widgets/kost_card.dart';
import '../auth/login_screen.dart';
import '../favorite/favorites_screen.dart';
import '../kost/add_kost_screen.dart';
import '../kost/kost_detail_screen.dart';
import '../profile/change_password_screen.dart';
import '../profile/edit_profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final searchController = TextEditingController();

  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      if (mounted) {
        context.read<KostProvider>().fetchKosts();
      }
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Logout'),
          content: const Text('Apakah Anda yakin ingin keluar?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Tidak'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
              ),
              child: const Text('Ya'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirm != true) return;

    final authProvider = context.read<AuthProvider>();

    await authProvider.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _openEditProfileScreen() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const EditProfileScreen()),
    );

    if (!mounted) return;

    if (result == true) {
      setState(() {});
    }
  }

  Future<void> _openChangePasswordScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ChangePasswordScreen()),
    );
  }

  Future<void> _searchKost() async {
    await context.read<KostProvider>().fetchKosts(
      search: searchController.text.trim(),
    );
  }

  Future<void> _refreshKost() async {
    searchController.clear();
    await context.read<KostProvider>().fetchKosts();
  }

  Future<void> _openKostDetail(int kostId) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => KostDetailScreen(kostId: kostId)),
    );

    if (!mounted) return;

    if (result == true) {
      await context.read<KostProvider>().fetchKosts();
    }
  }

  void _openAddKostScreen() {
    setState(() {
      selectedIndex = 1;
    });
  }

  void _openFavoritesScreen() {
    setState(() {
      selectedIndex = 1;
    });
  }

  List<KostModel> _filterKostByRole({
    required List<KostModel> kosts,
    required int? userId,
    required String? role,
  }) {
    if (role == 'pemilik') {
      return kosts.where((kost) => kost.ownerId == userId).toList();
    }

    return kosts;
  }

  Widget _buildRoleBanner({required String? name, required String? role}) {
    final isPemilik = role == 'pemilik';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isPemilik ? const Color(0xFFFFF7ED) : const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isPemilik ? const Color(0xFFFED7AA) : const Color(0xFFBFDBFE),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              isPemilik
                  ? Icons.manage_accounts_outlined
                  : Icons.school_outlined,
              size: 34,
              color: isPemilik
                  ? const Color(0xFFF97316)
                  : const Color(0xFF2563EB),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, ${name ?? 'Pengguna'}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isPemilik
                      ? 'Kelola data kost, foto, dan informasi kost kamu.'
                      : 'Cari kost, simpan favorite, dan beri review.',
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards() {
    final user = context.watch<AuthProvider>().user;

    return Consumer<KostProvider>(
      builder: (context, kostProvider, child) {
        final displayedKosts = _filterKostByRole(
          kosts: kostProvider.kosts,
          userId: user?.id,
          role: user?.role,
        );

        final total = displayedKosts.length;
        final available = displayedKosts
            .where((kost) => kost.status == 'available')
            .length;
        final full = displayedKosts
            .where((kost) => kost.status == 'full')
            .length;

        return Row(
          children: [
            Expanded(
              child: _statCard(
                title: user?.role == 'pemilik' ? 'Kost Saya' : 'Total Kost',
                value: total.toString(),
                icon: Icons.home_work_outlined,
                color: const Color(0xFF2563EB),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _statCard(
                title: 'Tersedia',
                value: available.toString(),
                icon: Icons.check_circle_outline,
                color: const Color(0xFF16A34A),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _statCard(
                title: 'Penuh',
                value: full.toString(),
                icon: Icons.cancel_outlined,
                color: const Color(0xFFDC2626),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(String? role) {
    final isMahasiswa = role == 'mahasiswa';
    final isPemilik = role == 'pemilik';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Menu Cepat',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        if (isMahasiswa)
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _openFavoritesScreen,
                  icon: const Icon(Icons.favorite_border),
                  label: const Text('Favorite'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _refreshKost,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh'),
                ),
              ),
            ],
          ),
        if (isPemilik)
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _openAddKostScreen,
                  icon: const Icon(Icons.add_home_outlined),
                  label: const Text('Tambah Kost'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _refreshKost,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh'),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildSearchBar(String? role) {
    final isPemilik = role == 'pemilik';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isPemilik ? 'Cari Kost Saya' : 'Cari Kost',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _searchKost(),
                decoration: InputDecoration(
                  hintText: isPemilik
                      ? 'Cari kost milik kamu...'
                      : 'Cari kost atau kota...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 56,
              child: FilledButton(
                onPressed: _searchKost,
                child: const Icon(Icons.search),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyState(String? role) {
    final isPemilik = role == 'pemilik';

    final message = isPemilik
        ? 'Kamu belum menambahkan data kost'
        : 'Belum ada data kost';

    final description = isPemilik
        ? 'Klik tombol Tambah Kost untuk mulai mendaftarkan kost kamu.'
        : 'Coba refresh atau cari dengan kata kunci lain.';

    return Padding(
      padding: const EdgeInsets.only(top: 80),
      child: Column(
        children: [
          Icon(
            isPemilik ? Icons.home_work_outlined : Icons.search_off_outlined,
            size: 64,
            color: const Color(0xFF64748B),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF64748B)),
          ),
          if (isPemilik) ...[
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _openAddKostScreen,
              icon: const Icon(Icons.add_home_outlined),
              label: const Text('Tambah Kost'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildKostList() {
    final user = context.watch<AuthProvider>().user;

    return RefreshIndicator(
      onRefresh: _refreshKost,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildRoleBanner(name: user?.name, role: user?.role),
          const SizedBox(height: 20),
          _buildStatsCards(),
          const SizedBox(height: 20),
          _buildQuickActions(user?.role),
          const SizedBox(height: 20),
          _buildSearchBar(user?.role),
          const SizedBox(height: 20),
          Consumer<KostProvider>(
            builder: (context, kostProvider, child) {
              if (kostProvider.isLoading) {
                return const Padding(
                  padding: EdgeInsets.only(top: 80),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              if (kostProvider.errorMessage != null) {
                return Padding(
                  padding: const EdgeInsets.only(top: 80),
                  child: Column(
                    children: [
                      const Icon(Icons.error_outline, size: 56),
                      const SizedBox(height: 12),
                      Text(
                        kostProvider.errorMessage!,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _refreshKost,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                );
              }

              final displayedKosts = _filterKostByRole(
                kosts: kostProvider.kosts,
                userId: user?.id,
                role: user?.role,
              );

              if (displayedKosts.isEmpty) {
                return _buildEmptyState(user?.role);
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user?.role == 'pemilik'
                        ? 'Kost Milik Kamu'
                        : 'Rekomendasi Kost',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...displayedKosts.map((kost) {
                    return KostCard(
                      kost: kost,
                      onTap: () {
                        _openKostDetail(kost.id);
                      },
                    );
                  }),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProfilePage() {
    final user = context.watch<AuthProvider>().user;
    final role = user?.role ?? '-';
    final isPemilik = role == 'pemilik';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F000000),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              CircleAvatar(
                radius: 46,
                backgroundColor: isPemilik
                    ? const Color(0xFFFFEDD5)
                    : const Color(0xFFEFF6FF),
                child: Icon(
                  isPemilik
                      ? Icons.manage_accounts_outlined
                      : Icons.school_outlined,
                  size: 50,
                  color: isPemilik
                      ? const Color(0xFFF97316)
                      : const Color(0xFF2563EB),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                user?.name ?? 'Pengguna',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: isPemilik
                      ? const Color(0xFFFFF7ED)
                      : const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  isPemilik ? 'Pemilik Kost' : 'Mahasiswa',
                  style: TextStyle(
                    color: isPemilik
                        ? const Color(0xFFF97316)
                        : const Color(0xFF2563EB),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Informasi Akun',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        _profileTile(
          icon: Icons.person_outline,
          title: 'Nama',
          value: user?.name ?? '-',
        ),
        _profileTile(
          icon: Icons.email_outlined,
          title: 'Email',
          value: user?.email ?? '-',
        ),
        _profileTile(
          icon: Icons.phone_outlined,
          title: 'Nomor HP',
          value: user?.phone ?? 'Belum diisi',
        ),
        _profileTile(
          icon: Icons.badge_outlined,
          title: 'Role',
          value: isPemilik ? 'Pemilik Kost' : 'Mahasiswa',
        ),
        const SizedBox(height: 20),
        const Text(
          'Pengaturan Akun',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        _profileActionTile(
          icon: Icons.edit_outlined,
          title: 'Edit Profile',
          subtitle: 'Ubah nama dan nomor HP akun kamu.',
          onTap: _openEditProfileScreen,
        ),
        _profileActionTile(
          icon: Icons.lock_outline,
          title: 'Ubah Kata Sandi',
          subtitle: 'Perbarui password akun kamu.',
          onTap: _openChangePasswordScreen,
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: _logout,
          icon: const Icon(Icons.logout),
          label: const Text('Logout'),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFDC2626),
          ),
        ),
      ],
    );
  }

  Widget _profileTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF2563EB)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: const Color(0xFF2563EB)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }

  void _onNavbarSelected({
    required int index,
    required bool isMahasiswa,
    required bool isPemilik,
  }) {
    if (isMahasiswa) {
      setState(() {
        selectedIndex = index;
      });
      return;
    }

    if (isPemilik) {
      setState(() {
        selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final isMahasiswa = user?.role == 'mahasiswa';
    final isPemilik = user?.role == 'pemilik';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          selectedIndex == 2
              ? 'Profile'
              : isPemilik && selectedIndex == 1
              ? 'Tambah Kost'
              : isMahasiswa && selectedIndex == 1
              ? 'Favorite Kost'
              : isPemilik
              ? 'Kost Saya'
              : 'Daftar Kost',
        ),
        backgroundColor: const Color(0xFFF8FAFC),
      ),
      body: Builder(
        builder: (context) {
          if (selectedIndex == 2) {
            return _buildProfilePage();
          }

          if (isMahasiswa && selectedIndex == 1) {
            return const FavoritesScreen(showAppBar: false);
          }

          if (isPemilik && selectedIndex == 1) {
            return AddKostScreen(
              showAppBar: false,
              onSuccess: () async {
                if (!mounted) return;

                setState(() {
                  selectedIndex = 0;
                });

                await context.read<KostProvider>().fetchKosts();
              },
            );
          }

          return _buildKostList();
        },
      ),
      floatingActionButton: null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_work_outlined),
            selectedIcon: const Icon(Icons.home_work),
            label: isPemilik ? 'Kost Saya' : 'Daftar Kost',
          ),
          NavigationDestination(
            icon: Icon(
              isPemilik ? Icons.add_home_outlined : Icons.favorite_border,
            ),
            selectedIcon: Icon(isPemilik ? Icons.add_home : Icons.favorite),
            label: isPemilik ? 'Tambah' : 'Favorite',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        onDestinationSelected: (index) {
          _onNavbarSelected(
            index: index,
            isMahasiswa: isMahasiswa,
            isPemilik: isPemilik,
          );
        },
      ),
    );
  }
}
