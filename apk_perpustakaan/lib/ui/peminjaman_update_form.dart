import 'package:flutter/material.dart';
import '../model/peminjaman.dart';
import '../utils/session.dart';
import '../service/database_service.dart'; // pastikan ini sudah sesuai

class PeminjamanUpdateForm extends StatefulWidget {
  final Peminjaman peminjaman;

  const PeminjamanUpdateForm({Key? key, required this.peminjaman})
      : super(key: key);

  @override
  State<PeminjamanUpdateForm> createState() => _PeminjamanUpdateFormState();
}

class _PeminjamanUpdateFormState extends State<PeminjamanUpdateForm> {
  bool _loading = false;
  String? _role;

  @override
  void initState() {
    super.initState();
    _loadRole();
  }

  Future<void> _loadRole() async {
    final role = await Session.getRole();
    if (!mounted) return;
    setState(() => _role = role);
  }

  Future<void> _accPengembalian() async {
    setState(() => _loading = true);

    try {
      final updatedRows =
          await DatabaseService.accPengembalian(widget.peminjaman.id ?? 0);
      final isSuccess = updatedRows > 0;

      if (!mounted) return;

      setState(() => _loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isSuccess
                ? "Pengembalian berhasil di-ACC"
                : "Gagal ACC pengembalian",
          ),
          backgroundColor: isSuccess ? Colors.green : Colors.red,
        ),
      );

      if (isSuccess) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Terjadi kesalahan: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_role == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_role != 'admin') {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Akses Ditolak"),
          backgroundColor: Colors.red,
        ),
        body: const Center(
          child: Text(
            "Hanya admin yang dapat mengubah status peminjaman",
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("ACC Pengembalian"),
        backgroundColor: Colors.red.shade900,
      ),
      body: SingleChildScrollView(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.red.shade900, Colors.red.shade400],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 6,
                      offset: Offset(0, 4),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _infoRow("ID Buku", widget.peminjaman.bookId.toString()),
                    _infoRow("ID Peminjam", widget.peminjaman.userId.toString()),
                    _infoRow(
                        "Status Saat Ini", _statusLabel(widget.peminjaman.status)),
                    const SizedBox(height: 30),
                    ElevatedButton.icon(
                      onPressed: _loading ? null : _accPengembalian,
                      icon: const Icon(Icons.check_circle),
                      label: Text(_loading ? "Memproses..." : "ACC PENGEMBALIAN"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade900,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.red.shade900,
                fontSize: 16,
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(
              value,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'dipinjam':
        return 'Dipinjam';
      case 'menunggu_acc':
        return 'Menunggu ACC';
      case 'dikembalikan':
        return 'Dikembalikan';
      default:
        return status;
    }
  }
}
