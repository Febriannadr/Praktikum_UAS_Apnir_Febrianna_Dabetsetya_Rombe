import 'package:flutter/material.dart';

import '../models/employee.dart';
import '../services/employee_service.dart';
import 'employee_form_page.dart';
import 'upload_image_page.dart';

class DashboardPage extends StatefulWidget {
  final String userName;

  const DashboardPage({super.key, required this.userName});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _service = EmployeeService();
  final _searchController = TextEditingController();
  Map<String, dynamic> _dashboard = {};
  List<Employee> _employees = [];
  bool _loading = true;
  int? _highlightedEmployeeId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData({String keyword = ''}) async {
    setState(() => _loading = true);
    final dashboard = await _service.getDashboard();
    final employees = await _service.getEmployees(keyword: keyword);
    if (!mounted) return;
    final success = dashboard['success'] == true;
    final sortedEmployees = [...employees];
    if (_highlightedEmployeeId != null) {
      sortedEmployees.sort((a, b) {
        if (a.id == _highlightedEmployeeId && b.id != _highlightedEmployeeId) return -1;
        if (b.id == _highlightedEmployeeId && a.id != _highlightedEmployeeId) return 1;
        return 0;
      });
    }
    setState(() {
      _dashboard = (dashboard['data'] as Map<String, dynamic>?) ?? {};
      _employees = sortedEmployees;
      _loading = false;
    });
    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            dashboard['message']?.toString() ?? 'Gagal memuat dashboard',
          ),
        ),
      );
    }
  }

  Future<void> _openForm([Employee? employee]) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => EmployeeFormPage(employee: employee)),
    );
    if (result == true) {
      _loadData(keyword: _searchController.text.trim());
    }
  }

  Future<void> _openUpload(Employee employee) async {
    final result = await Navigator.push<int>(
      context,
      MaterialPageRoute(builder: (_) => UploadImagePage(employee: employee)),
    );
    if (result != null) {
      _highlightedEmployeeId = result;
      _loadData(keyword: _searchController.text.trim());
    }
  }

  Future<void> _delete(Employee employee) async {
    final result = await _service.deleteEmployee(employee.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result['message']?.toString() ?? 'Tidak diketahui')),
    );
    if (result['success'] == true) {
      _loadData(keyword: _searchController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final totalEmployees = _dashboard['total_employees']?.toString() ?? '0';
    final totalDepartments = _dashboard['total_departments']?.toString() ?? '0';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Karyawan'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => _loadData(keyword: _searchController.text.trim()),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          colorScheme.primary,
                          colorScheme.primary.withOpacity(0.82),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Icon(
                            Icons.space_dashboard_rounded,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Selamat Datang',
                                style: TextStyle(color: Colors.white70),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.userName,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Kelola data karyawan, cari data, dan update foto dari sini.',
                                style: TextStyle(color: Colors.white70, height: 1.4),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _statCard(
                          context,
                          'Total Karyawan',
                          totalEmployees,
                          Icons.groups_rounded,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _statCard(
                          context,
                          'Total Departemen',
                          totalDepartments,
                          Icons.apartment_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Cari nama, kode, atau departemen',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: IconButton(
                        onPressed: () => _loadData(keyword: _searchController.text.trim()),
                        icon: const Icon(Icons.search_rounded),
                      ),
                    ),
                    onSubmitted: (value) => _loadData(keyword: value.trim()),
                  ),
                  const SizedBox(height: 16),
                  ..._employees.map((employee) {
                    final imageUrl = _service.getImageUrl(employee.image);
                    final isHighlighted = employee.id == _highlightedEmployeeId;
                    return Card(
                      color: isHighlighted
                          ? colorScheme.primaryContainer.withOpacity(0.35)
                          : null,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                width: 74,
                                height: 74,
                                color: colorScheme.primaryContainer,
                                child: imageUrl.isNotEmpty
                                    ? Image.network(
                                        imageUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Icon(
                                          Icons.person,
                                          size: 30,
                                          color: colorScheme.onPrimaryContainer,
                                        ),
                                      )
                                    : Icon(
                                        Icons.person,
                                        size: 30,
                                        color: colorScheme.onPrimaryContainer,
                                      ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    employee.name,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${employee.position} • ${employee.department}',
                                    style: TextStyle(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      _tag(employee.employeeCode),
                                      if (employee.phone.isNotEmpty) _tag(employee.phone),
                                      if (imageUrl.isNotEmpty) _tag('Foto tersedia'),
                                      if (isHighlighted) _tag('Baru diupload'),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') _openForm(employee);
                                if (value == 'delete') _delete(employee);
                                if (value == 'upload') _openUpload(employee);
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(value: 'edit', child: Text('Edit')),
                                PopupMenuItem(value: 'upload', child: Text('Upload Gambar')),
                                PopupMenuItem(value: 'delete', child: Text('Hapus')),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
    );
  }

  Widget _statCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: colorScheme.onSecondaryContainer),
          ),
          const SizedBox(height: 12),
          Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: colorScheme.onSurfaceVariant)),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _tag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
