class Employee {
  final int id;
  final String name;
  final String employeeCode;
  final String department;
  final String position;
  final String phone;
  final String image;

  const Employee({
    required this.id,
    required this.name,
    required this.employeeCode,
    required this.department,
    required this.position,
    required this.phone,
    required this.image,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString(),
      employeeCode: (json['employee_code'] ?? '').toString(),
      department: (json['department'] ?? '').toString(),
      position: (json['position'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      image: (json['image'] ?? '').toString(),
    );
  }
}
