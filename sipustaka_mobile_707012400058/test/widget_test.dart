import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sipustaka_mobile_707012400058/main.dart';
import 'package:sipustaka_mobile_707012400058/services/api_service.dart';

void main() {
  testWidgets('SiPustaka renders catalog & guest loans tab without overflow', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final mockClient = MockClient((request) async {
      if (request.url.path.endsWith('/books')) {
        return http.Response(
          jsonEncode([
            {
              'id': 1,
              'judul': 'Pemrograman Flutter Lanjut',
              'penulis': 'H. Eben Haezer Thonak',
              'penerbit': 'Sistem Informasi Kota Cerdas',
              'tahun_terbit': 2026,
              'stok': 10,
              'cover_name': null,
              'cover_url': null,
              'created_at': '2026-12-03T09:00:00.000000Z',
              'updated_at': '2026-12-03T09:00:00.000000Z',
            },
          ]),
          200,
        );
      }
      return http.Response('[]', 200);
    });

    await tester.pumpWidget(SiPustakaApp(api: ApiService(client: mockClient)));
    await tester.pumpAndSettle();

    expect(find.text('Halo, Tamu 👋'), findsOneWidget);
    expect(find.text('Pemrograman Flutter Lanjut'), findsOneWidget);
    expect(find.text('Tambah Buku'), findsNothing);

    await tester.tap(find.text('Peminjaman'));
    await tester.pumpAndSettle();
    expect(find.text('Login Diperlukan'), findsOneWidget);
  });
}
