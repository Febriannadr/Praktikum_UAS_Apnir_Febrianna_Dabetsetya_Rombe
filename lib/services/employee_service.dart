import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../models/employee.dart';

class EmployeeService {
  // Sudah disesuaikan menggunakan IP Laptop kamu agar bisa diakses oleh HP Itel
  static const String baseUrl = 'http://192.168.43.131:8000/api';
  static const String uploadBaseUrl =
      'http://192.168.43.131:8000/api/image.php?file=';

  Future<List<Employee>> getEmployees({String keyword = ''}) async {
    try {
      final uri = Uri.parse('$baseUrl/employees_list.php?keyword=$keyword');
      final response = await http.get(uri).timeout(const Duration(seconds: 15));
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final data = (decoded['data'] as Map<String, dynamic>?) ?? {};
      final items = (data['employees'] as List?) ?? [];
      return items
          .whereType<Map<String, dynamic>>()
          .map(Employee.fromJson)
          .toList(growable: false);
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>> getDashboard() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/dashboard.php'))
          .timeout(const Duration(seconds: 15));
      return _parse(response.body);
    } catch (_) {
      return {
        'success': false,
        'message':
            'Gagal memuat dashboard. Cek status PHP Server dan database.',
        'data': {},
      };
    }
  }

  Future<Map<String, dynamic>> createEmployee(Map<String, String> body) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/employees_create.php'),
            body: body,
          )
          .timeout(const Duration(seconds: 15));
      return _parse(response.body);
    } catch (_) {
      return {
        'success': false,
        'message': 'Gagal menambah data. Backend belum terhubung.',
        'data': {},
      };
    }
  }

  Future<Map<String, dynamic>> updateEmployee(Map<String, String> body) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/employees_update.php'),
            body: body,
          )
          .timeout(const Duration(seconds: 15));
      return _parse(response.body);
    } catch (_) {
      return {
        'success': false,
        'message': 'Gagal mengubah data. Backend belum terhubung.',
        'data': {},
      };
    }
  }

  Future<Map<String, dynamic>> deleteEmployee(int id) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/employees_delete.php'),
        body: {'id': id.toString()},
      ).timeout(const Duration(seconds: 15));
      return _parse(response.body);
    } catch (_) {
      return {
        'success': false,
        'message': 'Gagal menghapus data. Backend belum terhubung.',
        'data': {},
      };
    }
  }

  Future<Map<String, dynamic>> uploadImage({
    required int id,
    required XFile file,
  }) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/employees_upload.php'),
      );
      request.fields['id'] = id.toString();
      if (kIsWeb) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'image',
            await file.readAsBytes(),
            filename: file.name,
          ),
        );
      } else {
        request.files
            .add(await http.MultipartFile.fromPath('image', file.path));
      }
      final streamed =
          await request.send().timeout(const Duration(seconds: 20));
      final response = await http.Response.fromStream(streamed);
      return _parse(response.body);
    } catch (_) {
      return {
        'success': false,
        'message': 'Gagal upload gambar. Cek backend dan koneksi.',
        'data': {},
      };
    }
  }

  String getImageUrl(String fileName) {
    if (fileName.isEmpty) return '';
    return '$uploadBaseUrl$fileName';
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
        'message': 'Response backend tidak valid. Cek error PHP atau URL API.',
        'data': {},
      };
    }
  }
}
