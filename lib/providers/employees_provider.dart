import 'package:flutter/material.dart';
import 'package:employees_app/models/employee.dart';
import 'package:employees_app/services/api.dart';

class EmployeesProvider extends ChangeNotifier {
  String? userName;
  List<Employee> employees = [];
  List<Department> departments = [];
  Map<String, dynamic>? stats;
  int total = 0;
  int page = 1;
  final int pageSize = 10;
  String search = '';
  int? departmentId;
  bool loading = false;
  String? error;

  int get pages => total == 0 ? 1 : (total / pageSize).ceil();

  Future<String?> login(String email, String password) async {
    try {
      final res = await Api.dio.post('/auth/login', data: {'email': email.trim(), 'password': password});
      Api.setToken(res.data['token']);
      userName = res.data['fullName'];
      return null;
    } catch (e) {
      return Api.error(e);
    }
  }

  void logout() {
    Api.setToken(null);
    userName = null;
    employees = [];
    departments = [];
    search = '';
    departmentId = null;
    page = 1;
  }

  Future<void> loadAll() async {
    await loadDepartments();
    await loadEmployees();
  }

  Future<void> loadDepartments() async {
    try {
      final res = await Api.dio.get('/departments');
      departments = (res.data as List).map((j) => Department.fromJson(j)).toList();
      notifyListeners();
    } catch (e) {
      error = Api.error(e);
    }
  }

  Future<void> loadEmployees() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final res = await Api.dio.get('/employees', queryParameters: {
        if (search.isNotEmpty) 'search': search,
        if (departmentId != null) 'departmentId': departmentId,
        'page': page,
        'pageSize': pageSize,
      });
      employees = (res.data['items'] as List).map((j) => Employee.fromJson(j)).toList();
      total = res.data['total'];
    } catch (e) {
      error = Api.error(e);
    }
    loading = false;
    notifyListeners();
  }

  void setSearch(String s) {
    search = s.trim();
    page = 1;
    loadEmployees();
  }

  void setDepartment(int? id) {
    departmentId = id;
    page = 1;
    loadEmployees();
  }

  void goTo(int p) {
    if (p < 1 || p > pages) return;
    page = p;
    loadEmployees();
  }

  Future<String?> save(Employee e, {int? id}) async {
    try {
      if (id == null) {
        await Api.dio.post('/employees', data: e.toJson());
      } else {
        await Api.dio.put('/employees/$id', data: e.toJson());
      }
      await loadAll();
      return null;
    } catch (err) {
      return Api.error(err);
    }
  }

  Future<String?> delete(int id) async {
    try {
      await Api.dio.delete('/employees/$id');
      await loadAll();
      return null;
    } catch (e) {
      return Api.error(e);
    }
  }

  Future<String?> addDepartment(String name) async {
    try {
      await Api.dio.post('/departments', data: {'name': name.trim()});
      await loadDepartments();
      return null;
    } catch (e) {
      return Api.error(e);
    }
  }

  Future<String?> deleteDepartment(int id) async {
    try {
      await Api.dio.delete('/departments/$id');
      await loadDepartments();
      return null;
    } catch (e) {
      return Api.error(e);
    }
  }

  Future<void> loadStats() async {
    try {
      final res = await Api.dio.get('/employees/stats');
      stats = res.data;
    } catch (e) {
      error = Api.error(e);
    }
    notifyListeners();
  }
}
