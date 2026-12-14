import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:web_login/auth/auth_api.dart';
import 'package:web_login/auth/validators.dart';
import 'package:web_login/pages/login_page.dart';
import 'package:flutter/material.dart';

void main() {
  test('strong password rules', () {
    expect(Validators.password(''), Validators.passwordRequired);
    expect(Validators.password('password'), Validators.passwordWeak);
    expect(Validators.password('Passw0rd'), Validators.passwordWeak);
    expect(Validators.password('Str0ng!Pass'), isNull);
  });

  testWidgets('login with mocked API', (tester) async {
    final client = MockClient((req) async {
      expect(req.url.path, '/api/login');
      expect(jsonDecode(req.body)['username'], 'somkiat');
      return http.Response(jsonEncode({'message': 'Welcome'}), 200);
    });
    await tester.pumpWidget(
        MaterialApp(home: LoginPage(api: AuthApi(client: client))));
    await tester.enterText(find.bySemanticsLabel('Username'), 'somkiat');
    await tester.enterText(find.bySemanticsLabel('Password'), 'Str0ng!Pass');
    await tester.tap(find.text('Login').last);
    await tester.pumpAndSettle();
    expect(find.text('Welcome'), findsOneWidget);
  });
}
