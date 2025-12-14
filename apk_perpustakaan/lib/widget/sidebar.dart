import 'package:flutter/material.dart';
import '../ui/login.dart';
import '../ui/buku_page.dart';
import '../ui/peminjaman_page.dart';
import '../ui/admin_acc_page.dart';
import '../utils/session.dart';

class Sidebar extends StatefulWidget {
  const Sidebar({Key? key}) : super(key: key);

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> {
  String? role;
  String? nama;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  Future<void> _loadSession() async {
    final r = await Session.getRole();
    final n = await Session.getName();
    if (!mounted) return;
    setState(() {
      role = r?.toLowerCase();
      nama = n;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                UserAccountsDrawerHeader(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.red.shade900, Colors.red.shade600],
                    ),
                  ),
                  accountName: Text(
                    nama ?? "-",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  accountEmail: Text(role?.toUpperCase() ?? ""),
                  currentAccountPicture: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.person,
                      size: 40,
                      color: Colors.red.shade900,
                    ),
                  ),
                ),

                _menu(
                  icon: Icons.menu_book,
                  text: "Daftar Buku",
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const BukuPage()),
                    );
                  },
                ),

                if (role == "user")
                  _menu(
                    icon: Icons.bookmark,
                    text: "Peminjaman Saya",
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const PeminjamanPage()),
                      );
                    },
                  ),

                if (role == "admin")
                  _menu(
                    icon: Icons.verified,
                    text: "ACC Pengembalian",
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const AdminAccPage()),
                      );
                    },
                  ),

                const Spacer(),

                const Divider(),
                _menu(
                  icon: Icons.logout,
                  text: "Logout",
                  color: Colors.red.shade900,
                  onTap: () async {
                    await Session.clear();
                    if (!mounted) return;
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginPage()),
                      (route) => false,
                    );
                  },
                ),
              ],
            ),
    );
  }

  Widget _menu({
    required IconData icon,
    required String text,
    Color? color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: color ?? Colors.red.shade900),
      title: Text(
        text,
        style: TextStyle(
          color: color ?? Colors.black87,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: onTap,
    );
  }
}
