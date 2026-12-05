import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile11/main.dart';
import 'package:mobile11/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Blog Post renders home header and post list without overflow', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final mockClient = MockClient((request) async {
      if (request.url.path.endsWith('/posts')) {
        return http.Response(
          jsonEncode([
            {
              'id': 1,
              'user_id': 1,
              'title': 'Belajar Konsumsi REST API Flutter',
              'content': 'Menghubungkan Flutter Cubit dengan Laravel API.',
              'file_name': null,
              'file_url': null,
              'created_at': '2026-12-03T09:00:00.000000Z',
              'updated_at': '2026-12-03T09:00:00.000000Z',
            },
          ]),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    await tester.pumpWidget(MyApp(api: ApiService(client: mockClient)));
    await tester.pumpAndSettle();

    expect(find.text('Halo, Tamu 👋'), findsOneWidget);
    expect(find.text('Belajar Konsumsi REST API Flutter'), findsOneWidget);
    expect(find.text('Tulis Post'), findsOneWidget);
  });
}
