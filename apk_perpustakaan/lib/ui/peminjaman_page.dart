import 'package:flutter/material.dart';
import '../model/peminjaman.dart';
import '../service/database_service.dart';
import '../utils/session.dart';
import 'peminjaman_detail.dart';
import '../constants.dart';

class PeminjamanPage extends StatefulWidget {
  const PeminjamanPage({Key? key}) : super(key: key);

  @override
  State<PeminjamanPage> createState() => _PeminjamanPageState();
}

class _PeminjamanPageState extends State<PeminjamanPage> {
  late Future<List<Peminjaman>> _futurePeminjaman;
  int? _userId;

  @override
  void initState() {
    super.initState();
    _loadUserAndData();
  }

  Future<void> _loadUserAndData() async {
    final userId = await Session.getUserId();
    if (!mounted) return;
    setState(() => _userId = userId);
    _refresh();
  }

  Future<List<Peminjaman>> _loadData() async {
    if (_userId == null) return [];
    final all = await DatabaseService.getAllPeminjaman();
    return all.where((p) => p.userId == _userId).toList();
  }

  void _refresh() {
    setState(() {
      _futurePeminjaman = _loadData();
    });
  }

  Future<void> _kembalikan(Peminjaman p) async {
    p.status = AppConstants.statusMenungguAcc;
    await DatabaseService.updatePeminjaman(p);
    _refresh();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Permintaan pengembalian terkirim"),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Peminjaman Saya"),
        backgroundColor: Colors.red.shade900,
      ),
      body: FutureBuilder<List<Peminjaman>>(
        future: _futurePeminjaman,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text("Gagal memuat data"));
          }

          final data = snapshot.data ?? [];

          if (data.isEmpty) {
            return const Center(child: Text("Belum ada peminjaman"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: data.length,
            itemBuilder: (context, index) {
              final p = data[index];

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PeminjamanDetail(peminjaman: p),
                    ),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      colors: [Colors.red.shade900, Colors.red.shade400],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 6,
                        offset: Offset(0, 4),
                      )
                    ],
                  ),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    leading: const Icon(Icons.book, color: Colors.white, size: 32),
                    title: Text(
                      "ID Buku: ${p.bookId}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Text(
                      "Status: ${_statusLabel(p.status)}",
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    trailing: _buildActionButton(p),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildActionButton(Peminjaman p) {
    if (p.status == AppConstants.statusDipinjam) {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.red.shade900,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: () => _kembalikan(p),
        child: const Text(
          "KEMBALIKAN",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        ),
      );
    }

    return const Text(
      "MENUNGGU / SELESAI",
      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
    );
  }

  String _statusLabel(String status) {
    switch (status) {
      case AppConstants.statusDipinjam:
        return 'Dipinjam';
      case AppConstants.statusMenungguAcc:
        return 'Menunggu ACC';
      case AppConstants.statusDikembalikan:
        return 'Dikembalikan';
      default:
        return status;
    }
  }
}
