import 'package:flutter/material.dart';
import '../model/peminjaman.dart';

class PeminjamanDetail extends StatelessWidget {
  final Peminjaman peminjaman;

  const PeminjamanDetail({Key? key, required this.peminjaman})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Peminjaman"),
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
                  MediaQuery.of(context).padding.top,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.red.shade900,
                  Colors.red.shade400,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderCard(),
                const SizedBox(height: 20),
                _buildInfoCard(
                  icon: Icons.book,
                  title: "ID Buku",
                  value: peminjaman.bookId.toString(),
                ),
                _buildInfoCard(
                  icon: Icons.person,
                  title: "ID Peminjam",
                  value: peminjaman.userId.toString(),
                ),
                _buildInfoCard(
                  icon: Icons.date_range,
                  title: "Tanggal Pinjam",
                  value: peminjaman.tanggalPinjam,
                ),
                _buildInfoCard(
                  icon: Icons.assignment_turned_in,
                  title: "Status",
                  value: _statusLabel(peminjaman.status),
                ),
                if (peminjaman.tanggalKembali != null)
                  _buildInfoCard(
                    icon: Icons.event_available,
                    title: "Tanggal Kembali",
                    value: peminjaman.tanggalKembali!,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Row(
        children: [
          Icon(
            Icons.menu_book,
            size: 48,
            color: Colors.red.shade900,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              "Peminjaman Buku",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.red.shade900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: Offset(0, 4),
          )
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.red.shade900),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red.shade900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(fontSize: 16),
                ),
              ],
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
