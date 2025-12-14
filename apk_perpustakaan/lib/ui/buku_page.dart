import 'package:flutter/material.dart';
import '../model/buku.dart';
import '../model/peminjaman.dart';
import '../service/database_service.dart';
import '../utils/session.dart';
import '../constants.dart';
import 'buku_create_form.dart';
import 'buku_update_form.dart';
import 'buku_detail.dart'; // file baru BukuDetailPage

class BukuPage extends StatefulWidget {
  const BukuPage({Key? key}) : super(key: key);

  @override
  State<BukuPage> createState() => _BukuPageState();
}

class _BukuPageState extends State<BukuPage> {
  late Future<List<Buku>> _futureBuku;
  String? _role;
  int? _userId;

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  Future<void> _loadSession() async {
    final role = await Session.getRole();
    final userId = await Session.getUserId();

    if (!mounted) return;
    setState(() {
      _role = role;
      _userId = userId;
      _futureBuku = DatabaseService.getAllBuku();
    });
  }

  void _refresh() {
    setState(() {
      _futureBuku = DatabaseService.getAllBuku();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar Buku"),
        backgroundColor: AppConstants.primaryColor,
        actions: [
          if (_role == AppConstants.roleAdmin)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BukuCreateForm()),
                );
                _refresh();
              },
            )
        ],
      ),
      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppConstants.primaryColor, AppConstants.secondaryColor],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: FutureBuilder<List<Buku>>(
            future: _futureBuku,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                );
              }

              if (snapshot.hasError) {
                return const Center(
                  child: Text(
                    "Gagal memuat data",
                    style: TextStyle(color: Colors.white),
                  ),
                );
              }

              final data = snapshot.data ?? [];

              if (data.isEmpty) {
                return const Center(
                  child: Text(
                    "Tidak ada buku",
                    style: TextStyle(color: Colors.white),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                itemCount: data.length,
                itemBuilder: (context, i) {
                  final buku = data[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
                    ),
                    child: ListTile(
                      leading: Icon(Icons.menu_book, color: AppConstants.primaryColor, size: 36),
                      title: Text(buku.judul, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("Penulis: ${buku.penulis}\nStok: ${buku.stok}"),
                      isThreeLine: true,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BukuDetailPage(buku: buku),
                          ),
                        );
                      },
                      trailing: _role == AppConstants.roleAdmin
                          ? _buildAdminActions(buku)
                          : (_role == AppConstants.roleUser ? _buildUserAction(buku) : null),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildAdminActions(Buku buku) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.edit, color: Colors.orange),
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => BukuUpdateForm(buku: buku)),
            );
            _refresh();
          },
        ),
        IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () async {
            final confirm = await showDialog<bool>(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text("Hapus Buku"),
                content: const Text("Yakin ingin menghapus buku ini?"),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context, false), child: const Text("Batal")),
                  ElevatedButton(
                      onPressed: () => Navigator.pop(context, true), child: const Text("Hapus")),
                ],
              ),
            );

            if (confirm == true) {
              final ok = await DatabaseService.deleteBuku(buku.id);
              if (ok > 0) _refresh();
            }
          },
        ),
      ],
    );
  }

  Widget _buildUserAction(Buku buku) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(backgroundColor: AppConstants.primaryColor),
      child: const Text("PINJAM"),
      onPressed: buku.stok <= 0 || _userId == null
          ? null
          : () async {
              final p = Peminjaman(
                id: 0,
                userId: _userId!,
                bookId: buku.id,
                tanggalPinjam: DateTime.now().toString(),
                tanggalKembali: "",
                status: AppConstants.statusDipinjam,
              );

              final success = await DatabaseService.addPeminjaman(p);

              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(success > 0 ? "Buku berhasil dipinjam" : "Gagal meminjam buku"),
                  backgroundColor:
                      success > 0 ? AppConstants.successColor : AppConstants.errorColor,
                ),
              );

              if (success > 0) _refresh();
            },
    );
  }
}