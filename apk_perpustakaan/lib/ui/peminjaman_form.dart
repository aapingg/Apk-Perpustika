import 'package:flutter/material.dart';
import '../model/buku.dart';
import '../model/peminjaman.dart';
import '../service/database_service.dart';
import '../utils/session.dart';
import '../constants.dart';

class PeminjamanForm extends StatefulWidget {
  const PeminjamanForm({Key? key}) : super(key: key);

  @override
  State<PeminjamanForm> createState() => _PeminjamanFormState();
}

class _PeminjamanFormState extends State<PeminjamanForm> {
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  String? _role;
  int? _userId;

  Buku? _selectedBuku;
  List<Buku> _bukuList = [];

  @override
  void initState() {
    super.initState();
    _loadRoleAndUser();
    _loadBuku();
  }

  Future<void> _loadRoleAndUser() async {
    final role = await Session.getRole();
    final userId = await Session.getUserId();
    if (!mounted) return;
    setState(() {
      _role = role;
      _userId = userId;
    });
  }

  Future<void> _loadBuku() async {
    try {
      final data = await DatabaseService.getAllBuku();
      if (!mounted) return;
      setState(() {
        _bukuList = data.where((b) => b.stok > 0).toList();
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Gagal memuat data buku"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _selectedBuku == null || _userId == null) return;

    setState(() => _loading = true);

    final peminjaman = Peminjaman(
      id: 0,
      userId: _userId!,
      bookId: _selectedBuku!.id,
      tanggalPinjam: DateTime.now().toString(),
      tanggalKembali: "",
      status: AppConstants.statusDipinjam,
    );

    final success = await DatabaseService.addPeminjaman(peminjaman);

    setState(() => _loading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success > 0 ? "Buku berhasil dipinjam" : "Gagal meminjam buku",
        ),
        backgroundColor: success > 0 ? Colors.green : Colors.red,
      ),
    );

    if (success > 0) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    if (_role == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_role != AppConstants.roleUser) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Akses Ditolak"),
          backgroundColor: Colors.red.shade900,
        ),
        body: const Center(
          child: Text("Hanya mahasiswa yang dapat meminjam buku"),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Form Peminjaman"),
        backgroundColor: Colors.red.shade900,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top -
                  kToolbarHeight,
            ),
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
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          "Pilih Buku",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.red.shade900,
                          ),
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<Buku>(
                          value: _selectedBuku,
                          items: _bukuList.map((buku) {
                            return DropdownMenuItem(
                              value: buku,
                              child: Text("${buku.judul} (Stok: ${buku.stok})"),
                            );
                          }).toList(),
                          onChanged: (val) => setState(() => _selectedBuku = val),
                          validator: (val) =>
                              val == null ? "Pilih buku terlebih dahulu" : null,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        ElevatedButton.icon(
                          onPressed: _loading ? null : _submit,
                          icon: const Icon(Icons.book),
                          label: Text(_loading ? "Memproses..." : "PINJAM BUKU"),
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
        ),
      ),
    );
  }
}
