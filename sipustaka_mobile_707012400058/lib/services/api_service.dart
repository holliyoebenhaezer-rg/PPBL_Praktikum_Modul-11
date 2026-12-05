import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../models/book.dart';
import '../models/loan.dart';
import '../models/upload_file.dart';
import '../models/user.dart';

// ============================================================
// API SERVICE SIPUSTAKA
// ============================================================
// Semua komunikasi REST API Laravel SiPustaka (auth, books, loans).
// Menangani status 200/201, 401, 403, 404, 409, 422, serta koneksi mati (0).

class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException(this.message, this.statusCode);

  @override
  String toString() => message;
}

class ApiService {
  static const _tokenKey = 'sipustaka_token';

  final http.Client client;

  ApiService({http.Client? client}) : client = client ?? http.Client();

  // ----------------------------------------------------------
  // 1. PENYIMPANAN TOKEN SANCTUM
  // ----------------------------------------------------------
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // ----------------------------------------------------------
  // 2. HELPER HTTP & PENANGANAN ERROR (401, 403, 404, 409, 422)
  // ----------------------------------------------------------
  Uri _url(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  Future<Map<String, String>> _headers({bool withToken = false}) async {
    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (withToken) {
      final token = await getToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    http.Response response;
    try {
      response = await request().timeout(const Duration(seconds: 10));
    } catch (_) {
      throw ApiException(
        'Tidak bisa terhubung ke server SiPustaka.\n'
        'Pastikan Laravel berjalan di ${ApiConfig.baseUrl}',
        0,
      );
    }

    dynamic data;
    try {
      data = response.body.isEmpty ? null : jsonDecode(response.body);
    } catch (_) {
      data = null;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    String message = 'Terjadi kesalahan (kode ${response.statusCode})';
    if (response.statusCode == 401 &&
        data is Map &&
        data['message'] == 'Unauthenticated.') {
      message = 'Sesi login habis, silakan login ulang';
    } else if (response.statusCode == 422 &&
        data is Map &&
        data['errors'] is Map) {
      final errors = data['errors'] as Map;
      message = errors.values
          .map((e) => e is List && e.isNotEmpty ? e.first.toString() : '$e')
          .join('\n');
    } else if (data is Map && data['message'] != null) {
      message = data['message'].toString();
    } else if (response.statusCode == 403) {
      message = 'Anda tidak memiliki izin untuk aksi ini (403)';
    } else if (response.statusCode == 404) {
      message = 'Data tidak ditemukan (404)';
    } else if (response.statusCode == 409) {
      message = 'Data sudah terdaftar (409)';
    }

    throw ApiException(message, response.statusCode);
  }

  // ----------------------------------------------------------
  // 3. AUTENTIKASI (/api/auth/*)
  // ----------------------------------------------------------
  Future<void> register(String name, String email, String password) async {
    await _send(() async => client.post(
          _url('/auth/register'),
          headers: await _headers(),
          body: jsonEncode({
            'name': name,
            'email': email,
            'password': password,
          }),
        ));
  }

  Future<User> login(String email, String password) async {
    final data = await _send(() async => client.post(
          _url('/auth/login'),
          headers: await _headers(),
          body: jsonEncode({'email': email, 'password': password}),
        ));
    await saveToken(data['access_token']);
    return User.fromJson(data['user']);
  }

  Future<User> getMe() async {
    final data = await _send(() async => client.get(
          _url('/auth/me'),
          headers: await _headers(withToken: true),
        ));
    return User.fromJson(data);
  }

  Future<void> logout() async {
    try {
      await _send(() async => client.post(
            _url('/auth/logout'),
            headers: await _headers(withToken: true),
          ));
    } finally {
      await removeToken();
    }
  }

  // ----------------------------------------------------------
  // 4. KATALOG BUKU (/api/books)
  // ----------------------------------------------------------
  Future<List<Book>> getBooks() async {
    final data = await _send(() async => client.get(
          _url('/books'),
          headers: await _headers(),
        ));
    return (data as List).map((item) => Book.fromJson(item)).toList();
  }

  Future<Book> getBook(int id) async {
    final data = await _send(() async => client.get(
          _url('/books/$id'),
          headers: await _headers(),
        ));
    return Book.fromJson(data);
  }

  Future<http.Response> _sendMultipartBook(
    String path,
    Map<String, String> fields,
    UploadFile? cover,
  ) async {
    final request = http.MultipartRequest('POST', _url(path));

    final headers = await _headers(withToken: true);
    headers.remove('Content-Type');
    request.headers.addAll(headers);
    request.fields.addAll(fields);

    if (cover != null) {
      request.files.add(http.MultipartFile.fromBytes(
        'cover',
        cover.bytes,
        filename: cover.name,
      ));
    }

    final streamed = await client.send(request);
    return http.Response.fromStream(streamed);
  }

  Future<Book> createBook({
    required String judul,
    required String penulis,
    required String penerbit,
    required int tahunTerbit,
    required int stok,
    UploadFile? cover,
  }) async {
    final data = await _send(() => _sendMultipartBook(
          '/books',
          {
            'judul': judul,
            'penulis': penulis,
            'penerbit': penerbit,
            'tahun_terbit': '$tahunTerbit',
            'stok': '$stok',
          },
          cover,
        ));
    return Book.fromJson(data);
  }

  Future<Book> updateBook(
    int id, {
    required String judul,
    required String penulis,
    required String penerbit,
    required int tahunTerbit,
    required int stok,
    UploadFile? cover,
    bool removeCover = false,
  }) async {
    final data = await _send(() => _sendMultipartBook(
          '/books/$id',
          {
            '_method': 'PATCH',
            'judul': judul,
            'penulis': penulis,
            'penerbit': penerbit,
            'tahun_terbit': '$tahunTerbit',
            'stok': '$stok',
            if (removeCover) 'remove_cover': '1',
          },
          cover,
        ));
    return Book.fromJson(data);
  }

  Future<void> deleteBook(int id) async {
    await _send(() async => client.delete(
          _url('/books/$id'),
          headers: await _headers(withToken: true),
        ));
  }

  // ----------------------------------------------------------
  // 5. PEMINJAMAN BUKU (/api/loans)
  // ----------------------------------------------------------
  Future<List<Loan>> getLoans() async {
    final data = await _send(() async => client.get(
          _url('/loans'),
          headers: await _headers(withToken: true),
        ));
    return (data as List).map((item) => Loan.fromJson(item)).toList();
  }

  Future<Loan> getLoan(int id) async {
    final data = await _send(() async => client.get(
          _url('/loans/$id'),
          headers: await _headers(withToken: true),
        ));
    return Loan.fromJson(data);
  }

  Future<Loan> createLoan({
    required int bookId,
    required String tanggalPinjam,
    String? tanggalKembali,
  }) async {
    final data = await _send(() async => client.post(
          _url('/loans'),
          headers: await _headers(withToken: true),
          body: jsonEncode({
            'book_id': bookId,
            'tanggal_pinjam': tanggalPinjam,
            if (tanggalKembali != null && tanggalKembali.isNotEmpty)
              'tanggal_kembali': tanggalKembali,
            'status': 'Dipinjam',
          }),
        ));
    return Loan.fromJson(data);
  }

  Future<Loan> updateLoanStatus(
    int id, {
    required String status,
    String? tanggalKembali,
  }) async {
    final data = await _send(() async => client.patch(
          _url('/loans/$id'),
          headers: await _headers(withToken: true),
          body: jsonEncode({
            'status': status,
            if (tanggalKembali != null && tanggalKembali.isNotEmpty)
              'tanggal_kembali': tanggalKembali,
          }),
        ));
    return Loan.fromJson(data);
  }

  Future<void> deleteLoan(int id) async {
    await _send(() async => client.delete(
          _url('/loans/$id'),
          headers: await _headers(withToken: true),
        ));
  }
}
