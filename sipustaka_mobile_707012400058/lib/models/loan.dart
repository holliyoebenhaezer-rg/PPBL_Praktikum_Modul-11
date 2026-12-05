import 'book.dart';
import 'user.dart';

// ============================================================
// MODEL LOAN (TRANSAKSI PEMINJAMAN BUKU SIPUSTAKA)
// ============================================================

class Loan {
  final int id;
  final int bookId;
  final int userId;
  final String tanggalPinjam;
  final String? tanggalKembali;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Book? book;
  final User? user;

  Loan({
    required this.id,
    required this.bookId,
    required this.userId,
    required this.tanggalPinjam,
    this.tanggalKembali,
    required this.status,
    this.createdAt,
    this.updatedAt,
    this.book,
    this.user,
  });

  factory Loan.fromJson(Map<String, dynamic> json) {
    return Loan(
      id: int.parse(json['id'].toString()),
      bookId: int.parse(json['book_id'].toString()),
      userId: int.parse(json['user_id'].toString()),
      tanggalPinjam: json['tanggal_pinjam']?.toString() ?? '',
      tanggalKembali: json['tanggal_kembali']?.toString(),
      status: json['status']?.toString() ?? 'Dipinjam',
      createdAt: DateTime.tryParse(json['created_at'] ?? '')?.toLocal(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '')?.toLocal(),
      book: json['book'] is Map<String, dynamic>
          ? Book.fromJson(json['book'] as Map<String, dynamic>)
          : null,
      user: json['user'] is Map<String, dynamic>
          ? User.fromJson(json['user'] as Map<String, dynamic>)
          : null,
    );
  }

  bool get isReturned => status.toLowerCase() == 'dikembalikan';
}
