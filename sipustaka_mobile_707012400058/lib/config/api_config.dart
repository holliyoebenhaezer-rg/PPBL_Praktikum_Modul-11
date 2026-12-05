// ============================================================
// KONFIGURASI ALAMAT API SIPUSTAKA
// ============================================================
// Jalankan Laravel SiPustaka (Modul 11) dengan perintah:
//   php artisan serve --host=0.0.0.0 --port=8000
//
// Gunakan '127.0.0.1' untuk Chrome Web / USB (adb reverse tcp:8000 tcp:8000),
// '10.0.2.2' untuk Android Emulator, atau '10.66.179.90' (IPv4 Wi-Fi laptop).

class ApiConfig {
  static const String ip = '127.0.0.1';
  static const String port = '8000';

  // Hasil akhirnya: http://127.0.0.1:8000/api
  static const String baseUrl = 'http://$ip:$port/api';
}
