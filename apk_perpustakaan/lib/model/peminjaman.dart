class Peminjaman {
  int? id;
  int userId;
  int bookId;
  String tanggalPinjam;
  String? tanggalKembali;
  String status;

  Peminjaman({
    this.id,
    required this.userId,
    required this.bookId,
    required this.tanggalPinjam,
    this.tanggalKembali,
    required this.status,
  });

  factory Peminjaman.fromMap(Map<String, dynamic> map) {
    return Peminjaman(
      id: map['id'],
      userId: map['userId'],
      bookId: map['bookId'],
      tanggalPinjam: map['tanggalPinjam'],
      tanggalKembali: map['tanggalKembali'],
      status: map['status'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'bookId': bookId,
      'tanggalPinjam': tanggalPinjam,
      'tanggalKembali': tanggalKembali,
      'status': status,
    };
  }
}
