import 'package:flutter/material.dart';
import '../model/buku.dart';
import '../service/database_service.dart';
import '../constants.dart';

class BukuUpdateForm extends StatefulWidget {
  final Buku buku;

  const BukuUpdateForm({Key? key, required this.buku}) : super(key: key);

  @override
  State<BukuUpdateForm> createState() => _BukuUpdateFormState();
}

class _BukuUpdateFormState extends State<BukuUpdateForm> {
  late TextEditingController _judulCtrl;
  late TextEditingController _penulisCtrl;
  late TextEditingController _stokCtrl;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _judulCtrl = TextEditingController(text: widget.buku.judul);
    _penulisCtrl = TextEditingController(text: widget.buku.penulis);
    _stokCtrl = TextEditingController(text: widget.buku.stok.toString());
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
    return Scaffold(
      appBar: AppBar(
        title: const Text("Update Buku"),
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
                      _inputField(
                          controller: _judulCtrl,
                          label: "Judul Buku",
                          icon: Icons.menu_book),
                      _inputField(
                          controller: _penulisCtrl, label: "Penulis", icon: Icons.person),
                      _inputField(
                          controller: _stokCtrl,
                          label: "Stok",
                          icon: Icons.numbers,
                          isNumber: true),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _loading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppConstants.primaryColor,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppConstants.cardBorderRadius),
                            ),
                          ),
                          child: _loading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white),
                                )
                              : const Text("UPDATE BUKU"),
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
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
            borderSide: BorderSide(color: AppConstants.primaryColor, width: 2),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus(); // tutup keyboard

    if (_judulCtrl.text.isEmpty || _penulisCtrl.text.isEmpty || _stokCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Semua field harus diisi"), backgroundColor: Colors.red),
      );
      return;
    }

    final stok = int.tryParse(_stokCtrl.text);
    if (stok == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Stok harus berupa angka"), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _loading = true);

    final bukuBaru = Buku(
      id: widget.buku.id,
      judul: _judulCtrl.text,
      penulis: _penulisCtrl.text,
      stok: stok,
    );

    final updated = await DatabaseService.updateBuku(bukuBaru);

    setState(() => _loading = false);

    if (updated > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Buku berhasil diperbarui"), backgroundColor: Colors.green),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Gagal memperbarui buku"), backgroundColor: Colors.red),
      );
    }
  }
}
