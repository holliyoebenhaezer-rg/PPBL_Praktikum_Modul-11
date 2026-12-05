// ============================================================
// MODEL BOOK (KATALOG BUKU SIPUSTAKA)
// ============================================================

class Book {
  final int id;
  final String judul;
  final String penulis;
  final String penerbit;
  final int tahunTerbit;
  final int stok;
  final String? coverName;
  final String? coverUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Book({
    required this.id,
    required this.judul,
    required this.penulis,
    required this.penerbit,
    required this.tahunTerbit,
    required this.stok,
    this.coverName,
    this.coverUrl,
    this.createdAt,
    this.updatedAt,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: int.parse(json['id'].toString()),
      judul: json['judul'] ?? '',
      penulis: json['penulis'] ?? '',
      penerbit: json['penerbit'] ?? '',
      tahunTerbit: int.tryParse(json['tahun_terbit'].toString()) ?? 0,
      stok: int.tryParse(json['stok'].toString()) ?? 0,
      coverName: json['cover_name'],
      coverUrl: json['cover_url'],
      createdAt: DateTime.tryParse(json['created_at'] ?? '')?.toLocal(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '')?.toLocal(),
    );
  }

  /// Apakah buku memiliki gambar sampul di server?
  bool get hasCover => coverUrl != null && coverUrl!.isNotEmpty;

  /// URL sampul dengan cache-busting agar gambar terbaru selalu termuat.
  String get coverImageUrl =>
      '$coverUrl?v=${updatedAt?.millisecondsSinceEpoch ?? id}';

  /// Apakah stok buku masih tersedia untuk dipinjam?
  bool get isAvailable => stok > 0;
}
