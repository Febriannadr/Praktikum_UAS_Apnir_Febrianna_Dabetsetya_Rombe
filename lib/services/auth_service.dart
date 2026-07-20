import 'dart:convert';

import 'package:http/http.dart' as http;

class AuthService {
  // Sudah disesuaikan menggunakan IP Laptop kamu agar bisa diakses oleh HP Itel
  static const String baseUrl = 'http://192.168.43.131:8000/auth';

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    return _post(
      'login.php',
      {'email': email, 'password': password},
    );
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    return _post(
      'register.php',
      {'name': name, 'email': email, 'password': password},
    );
  }

  Future<Map<String, dynamic>> _post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/$endpoint'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      return _parse(response.body);
    } catch (_) {
      return {
        'success': false,
        'message':
            'Gagal terhubung ke backend. Cek status PHP Server dan database.',
        'data': {},
      };
    }
  }

  Map<String, dynamic> _parse(String body) {
    try {
      final decoded = jsonDecode(body);
      return decoded is Map<String, dynamic>
          ? decoded
          : {'success': false, 'message': 'Response tidak valid', 'data': {}};
    } catch (_) {
      return {
        'success': false,
        'message': 'Response backend tidak valid. Cek URL API atau error PHP.',
        'data': {},
      };
    }
  }
}
