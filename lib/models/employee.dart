class Department {
  final int id;
  final String name;
  final int employees;

  Department({required this.id, required this.name, this.employees = 0});

  factory Department.fromJson(Map<String, dynamic> j) =>
      Department(id: j['id'], name: j['name'] ?? '', employees: j['employees'] ?? 0);
}

class Employee {
  final int id;
  final String fullName;
  final String email;
  final String phone;
  final String jobTitle;
  final double salary;
  final DateTime hireDate;
  final bool isActive;
  final int departmentId;
  final String departmentName;

  Employee({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.jobTitle,
    required this.salary,
    required this.hireDate,
    required this.isActive,
    required this.departmentId,
    this.departmentName = '',
  });

  factory Employee.fromJson(Map<String, dynamic> j) => Employee(
        id: j['id'],
        fullName: j['fullName'] ?? '',
        email: j['email'] ?? '',
        phone: j['phone'] ?? '',
        jobTitle: j['jobTitle'] ?? '',
        salary: (j['salary'] as num).toDouble(),
        hireDate: DateTime.parse(j['hireDate']),
        isActive: j['isActive'] ?? true,
        departmentId: j['departmentId'],
        departmentName: j['departmentName'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'jobTitle': jobTitle,
        'salary': salary,
        'hireDate': '${hireDate.year}-${hireDate.month.toString().padLeft(2, '0')}-${hireDate.day.toString().padLeft(2, '0')}',
        'isActive': isActive,
        'departmentId': departmentId,
      };
}

String date(DateTime d) => '${d.day}/${d.month}/${d.year}';
