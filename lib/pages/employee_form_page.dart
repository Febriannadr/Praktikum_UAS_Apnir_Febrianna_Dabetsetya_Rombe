import 'package:flutter/material.dart';

import '../models/employee.dart';
import '../services/employee_service.dart';

class EmployeeFormPage extends StatefulWidget {
  final Employee? employee;

  const EmployeeFormPage({super.key, this.employee});

  @override
  State<EmployeeFormPage> createState() => _EmployeeFormPageState();
}

class _EmployeeFormPageState extends State<EmployeeFormPage> {
  final _service = EmployeeService();
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _departmentController = TextEditingController();
  final _positionController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _loading = false;

  bool get isEdit => widget.employee != null;

  @override
  void initState() {
    super.initState();
    final employee = widget.employee;
    if (employee != null) {
      _nameController.text = employee.name;
      _codeController.text = employee.employeeCode;
      _departmentController.text = employee.department;
      _positionController.text = employee.position;
      _phoneController.text = employee.phone;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _departmentController.dispose();
    _positionController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _loading = true);
    final body = {
      'name': _nameController.text.trim(),
      'employee_code': _codeController.text.trim(),
      'department': _departmentController.text.trim(),
      'position': _positionController.text.trim(),
      'phone': _phoneController.text.trim(),
    };

    final result = isEdit
        ? await _service.updateEmployee({
            'id': widget.employee!.id.toString(),
            ...body,
          })
        : await _service.createEmployee(body);

    if (!mounted) return;
    setState(() => _loading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result['message']?.toString() ?? 'Tidak diketahui')),
    );
    if (result['success'] == true) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Karyawan' : 'Tambah Karyawan')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              color: colorScheme.tertiaryContainer,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Icon(
                              isEdit ? Icons.edit_document : Icons.person_add_alt_1_rounded,
                              color: colorScheme.onTertiaryContainer,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isEdit ? 'Perbarui Data Karyawan' : 'Input Data Karyawan',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Lengkapi informasi utama agar data tampil rapi di dashboard.',
                                  style: TextStyle(color: colorScheme.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _field(_nameController, 'Nama', Icons.badge_outlined),
                      const SizedBox(height: 14),
                      _field(_codeController, 'Kode Karyawan', Icons.qr_code_rounded),
                      const SizedBox(height: 14),
                      _field(_departmentController, 'Departemen', Icons.apartment_rounded),
                      const SizedBox(height: 14),
                      _field(_positionController, 'Jabatan', Icons.work_outline_rounded),
                      const SizedBox(height: 14),
                      _field(_phoneController, 'No HP', Icons.phone_outlined),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _loading ? null : _save,
                          icon: Icon(_loading ? Icons.hourglass_top_rounded : Icons.save_rounded),
                          label: Text(_loading ? 'Menyimpan...' : 'Simpan Data'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController controller, String label, IconData icon) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
    );
  }
}
