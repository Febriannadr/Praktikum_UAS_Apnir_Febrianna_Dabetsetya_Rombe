import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/auth_shell.dart';
import 'dashboard_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _service = AuthService();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    final result = await _service.login(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );
    if (!mounted) return;
    setState(() => _loading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result['message']?.toString() ?? 'Tidak diketahui')),
    );
    if (result['success'] == true) {
      final data = (result['data'] as Map<String, dynamic>?) ?? {};
      final user = (data['user'] as Map<String, dynamic>?) ?? {};
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => DashboardPage(userName: user['name']?.toString() ?? 'User'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      icon: Icons.admin_panel_settings_rounded,
      title: 'Login Admin',
      subtitle:
          'Masuk ke dashboard untuk mengelola data karyawan, mencari data, dan memperbarui informasi dengan cepat.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Selamat Datang',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Silakan login menggunakan akun admin yang sudah terdaftar.',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              hintText: 'admin@email.com',
              prefixIcon: Icon(Icons.mail_outline_rounded),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _passwordController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Password',
              hintText: 'Masukkan password',
              prefixIcon: Icon(Icons.lock_outline_rounded),
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: _loading ? null : _submit,
            icon: Icon(_loading ? Icons.hourglass_top_rounded : Icons.login_rounded),
            label: Text(_loading ? 'Memproses...' : 'Masuk ke Dashboard'),
          ),
          const SizedBox(height: 12),
          Text(
            'Gunakan browser untuk melihat UI, lalu uji penuh di Android untuk presentasi akhir.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      footer: TextButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RegisterPage()),
          );
        },
        child: const Text('Belum punya akun? Register sekarang'),
      ),
    );
  }
}
