import 'package:flutter/material.dart';
import '../service/database_service.dart';
import '../constants.dart';
import '../utils/session.dart';
import '../model/buku.dart';

class BukuCreateForm extends StatefulWidget {
  const BukuCreateForm({Key? key}) : super(key: key);

  @override
  State<BukuCreateForm> createState() => _BukuCreateFormState();
}

class _BukuCreateFormState extends State<BukuCreateForm> {
  final _judulCtrl = TextEditingController();
  final _penulisCtrl = TextEditingController();
  final _stokCtrl = TextEditingController();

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

  @override
  void dispose() {
    _judulCtrl.dispose();
    _penulisCtrl.dispose();
    _stokCtrl.dispose();
    super.dispose();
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
          backgroundColor: AppConstants.primaryColor,
        ),
        body: const Center(
          child: Text("Hanya admin yang dapat menambah buku"),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Tambah Buku"),
        backgroundColor: AppConstants.primaryColor,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.defaultPadding),
                  child: Column(
                    children: [
                      Icon(Icons.library_add, size: 80, color: AppConstants.primaryColor),
                      const SizedBox(height: 24),
                      _inputField(controller: _judulCtrl, label: "Judul Buku", icon: Icons.menu_book),
                      _inputField(controller: _penulisCtrl, label: "Penulis", icon: Icons.person),
                      _inputField(controller: _stokCtrl, label: "Stok", icon: Icons.numbers, isNumber: true),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.save),
                          label: _loading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Text("SIMPAN BUKU"),
                          onPressed: _loading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppConstants.primaryColor,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
                            ),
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
    );
  }

  Future<void> _submit() async {
    if (_judulCtrl.text.isEmpty || _penulisCtrl.text.isEmpty || _stokCtrl.text.isEmpty) {
      _snack(AppConstants.msgFieldRequired, AppConstants.errorColor);
      return;
    }

    final stok = int.tryParse(_stokCtrl.text);
    if (stok == null) {
      _snack("Stok harus berupa angka", AppConstants.errorColor);
      return;
    }

    setState(() => _loading = true);

    final buku = Buku(id: 0, judul: _judulCtrl.text, penulis: _penulisCtrl.text, stok: stok);
    final success = await DatabaseService.addBuku(buku);

    if (!mounted) return;
    setState(() => _loading = false);

    _snack(
      success > 0 ? "Buku berhasil ditambahkan" : "Gagal menambah buku",
      success > 0 ? AppConstants.successColor : AppConstants.errorColor,
    );

    if (success > 0) Navigator.pop(context);
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
  }

  Widget _inputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isNumber = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppConstants.primaryColor),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
            borderSide: BorderSide(color: AppConstants.primaryColor, width: 2),
          ),
        ),
      ),
    );
  }
}
