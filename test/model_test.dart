import 'package:flutter_test/flutter_test.dart';
import 'package:employees_app/models/employee.dart';

void main() {
  test('employee json both ways', () {
    final e = Employee.fromJson({
      'id': 1, 'fullName': 'Youssef Elalfy', 'email': 'youssefelalfiy1@gmail.com', 'phone': '01000000000',
      'jobTitle': 'Developer', 'salary': 18000, 'hireDate': '2025-09-01T00:00:00', 'isActive': true,
      'departmentId': 1, 'departmentName': 'IT'
    });
    expect(e.salary, 18000.0);
    expect(e.toJson()['hireDate'], '2025-09-01');
  });
}
