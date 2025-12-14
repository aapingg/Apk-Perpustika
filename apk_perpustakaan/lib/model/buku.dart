class Buku {
  final int id;
  final String judul;
  final String penulis;
  final int stok;

  Buku({
    required this.id,
    required this.judul,
    required this.penulis,
    required this.stok,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'penulis': penulis,
      'stok': stok,
    };
  }

  factory Buku.fromMap(Map<String, dynamic> map) {
    return Buku(
      id: map['id'],
      judul: map['judul'],
      penulis: map['penulis'],
      stok: map['stok'],
    );
  }
}
