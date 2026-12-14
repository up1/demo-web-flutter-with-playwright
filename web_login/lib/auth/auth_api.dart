import 'dart:convert';

import 'package:http/http.dart' as http;

class LoginResult {
  final bool success;
  final String message;
  const LoginResult(this.success, this.message);
}

/// Calls POST {baseUrl}/api/login. The http.Client is injectable so the
/// call can be mocked (MockClient in Dart tests, page.route in Playwright).
class AuthApi {
  final http.Client _client;
  final String baseUrl;

  AuthApi({http.Client? client, this.baseUrl = ''})
      : _client = client ?? http.Client();

  Future<LoginResult> login(String username, String password) async {
    try {
      final res = await _client.post(
        Uri.parse('$baseUrl/api/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );
      final body = res.body.isNotEmpty
          ? jsonDecode(res.body) as Map<String, dynamic>
          : <String, dynamic>{};
      if (res.statusCode == 200) {
        return LoginResult(true, body['message'] as String? ?? 'Login success');
      }
      return LoginResult(false, body['message'] as String? ?? 'Login failed');
    } catch (_) {
      return const LoginResult(false, 'Network error');
    }
  }
}
