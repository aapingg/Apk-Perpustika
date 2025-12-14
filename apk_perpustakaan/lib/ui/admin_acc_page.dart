import 'package:flutter/material.dart';
import '../model/peminjaman.dart';
import '../service/database_service.dart';
import '../constants.dart';
import '../utils/session.dart';

class AdminAccPage extends StatefulWidget {
  const AdminAccPage({Key? key}) : super(key: key);

  @override
  State<AdminAccPage> createState() => _AdminAccPageState();
}

class _AdminAccPageState extends State<AdminAccPage> {
  late Future<List<Peminjaman>> _future;
  String? _role;

  @override
  void initState() {
    super.initState();
    _loadRole();
    _refresh();
  }

  Future<void> _loadRole() async {
    final role = await Session.getRole();
    if (!mounted) return;
    setState(() => _role = role);
  }

  void _refresh() {
    setState(() {
      _future = DatabaseService.getAllPeminjaman();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_role == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_role != AppConstants.roleAdmin) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Akses Ditolak"),
          backgroundColor: AppConstants.errorColor,
        ),
        body: const Center(
          child: Text("Hanya admin yang dapat ACC pengembalian"),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppConstants.primaryColor, AppConstants.secondaryColor],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: FutureBuilder<List<Peminjaman>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    "Terjadi kesalahan saat memuat data",
                    style: const TextStyle(color: Colors.white),
                  ),
                );
              }

              final list = snapshot.data ?? [];
              final data = list
                  .where((p) => p.status == AppConstants.statusMenungguAcc)
                  .toList();

              if (data.isEmpty) {
                return const Center(
                  child: Text(
                    "Tidak ada pengembalian menunggu ACC",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                );
              }

              return Padding(
                padding: const EdgeInsets.all(16),
                child: ListView.builder(
                  itemCount: data.length,
                  itemBuilder: (context, index) {
                    final p = data[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppConstants.cardBorderRadius),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "ID Buku: ${p.bookId}",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppConstants.primaryColor,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text("ID Peminjam: ${p.userId}"),
                            Text("Tanggal Pinjam: ${p.tanggalPinjam}"),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.check_circle),
                                label: const Text("ACC PENGEMBALIAN"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppConstants.primaryColor,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        AppConstants.buttonBorderRadius),
                                  ),
                                ),
                                onPressed: () async {
                                  final success = await DatabaseService
                                      .accPengembalian(p.id ?? 0);

                                  if (!mounted) return;

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        success == 1
                                            ? "Pengembalian berhasil di-ACC"
                                            : "Gagal ACC pengembalian",
                                      ),
                                      backgroundColor: success == 1
                                          ? AppConstants.successColor
                                          : AppConstants.errorColor,
                                    ),
                                  );

                                  if (success == 1) _refresh();
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
