import 'package:flutter/material.dart';
import '../ui/buku_page.dart';
import '../ui/peminjaman_page.dart';
import '../ui/buku_create_form.dart';
import '../ui/peminjaman_form.dart';
import '../utils/session.dart';
import '../constants.dart';

class Beranda extends StatelessWidget {
  const Beranda({super.key});

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;

    return FutureBuilder<String?>(
      future: Session.getRole(),
      builder: (context, snapshot) {
        final role = snapshot.data ?? AppConstants.roleUser;

        return Scaffold(
          drawer: _buildSidebar(context, role),
          body: SafeArea(
            child: Container(
              width: double.infinity,
              height: screenSize.height,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppConstants.primaryColor, AppConstants.secondaryColor],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: SingleChildScrollView(
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: screenSize.width < 700 ? screenSize.width : 700,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 20),
                          const Text(
                            "Selamat Datang di Perpustika!",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            "Kelola Data Buku dan Peminjaman dengan mudah.",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 18, color: Colors.white70),
                          ),
                          const SizedBox(height: 40),
                          Wrap(
                            spacing: 20,
                            runSpacing: 20,
                            alignment: WrapAlignment.center,
                            children: [
                              _buildCard(
                                context,
                                title: "Daftar Buku",
                                subtitle: "Lihat semua buku",
                                icon: Icons.menu_book,
                                color: Colors.orange.shade400,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const BukuPage()),
                                  );
                                },
                              ),
                              _buildCard(
                                context,
                                title: role == AppConstants.roleAdmin
                                    ? "Daftar Peminjaman"
                                    : "Peminjaman Saya",
                                subtitle: role == AppConstants.roleAdmin
                                    ? "Lihat semua peminjam"
                                    : "Riwayat pinjam buku",
                                icon: Icons.person,
                                color: Colors.blue.shade400,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const PeminjamanPage()),
                                  );
                                },
                              ),
                              if (role == AppConstants.roleAdmin) ...[
                                _buildCard(
                                  context,
                                  title: "Tambah Buku",
                                  subtitle: "Input buku baru",
                                  icon: Icons.add_box,
                                  color: Colors.green.shade400,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => const BukuCreateForm()),
                                    );
                                  },
                                ),
                                _buildCard(
                                  context,
                                  title: "Tambah Peminjam",
                                  subtitle: "Input peminjam baru",
                                  icon: Icons.add_circle,
                                  color: Colors.purple.shade400,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => const PeminjamanForm()),
                                    );
                                  },
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ================= SIDEBAR LANGSUNG DI BERANDA =================
  Widget _buildSidebar(BuildContext context, String role) {
    return Drawer(
      child: ListView(
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(role == AppConstants.roleAdmin ? "Admin" : "User"),
            accountEmail: const Text(""),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, color: Colors.red),
            ),
            decoration: BoxDecoration(color: Colors.red.shade900),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text("Beranda"),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.menu_book),
            title: const Text("Daftar Buku"),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BukuPage()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: Text(role == AppConstants.roleAdmin ? "Daftar Peminjaman" : "Peminjaman Saya"),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PeminjamanPage()),
            ),
          ),
          if (role == AppConstants.roleAdmin) ...[
            ListTile(
              leading: const Icon(Icons.add_box),
              title: const Text("Tambah Buku"),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BukuCreateForm()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.add_circle),
              title: const Text("Tambah Peminjam"),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PeminjamanForm()),
              ),
            ),
          ],
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text("Logout"),
            onTap: () async {
              await Session.logout();
              if (!context.mounted) return;
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCard(BuildContext context,
      {required String title,
      required String subtitle,
      required IconData icon,
      required Color color,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 250,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 6,
              offset: Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 48, color: Colors.white),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                  color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
