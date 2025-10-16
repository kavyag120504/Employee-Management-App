import 'dart:convert';
import 'package:http/http.dart' as http;
import '../employee_model.dart';
import '../leave_request_model.dart';

class ApiService {
  static const String baseUrl = 'http://10.7.22.82:5000';

  // Login
  static Future<http.Response> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/login');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    return response;
  }

  //  Get Employees with filter + pagination
  static Future<List<Employee>> fetchEmployees({
    String? department,
    int page = 1,
    int limit = 5,
  }) async {
    try {
      final queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
        if (department != null) 'department': department,
      };

      final uri = Uri.http('192.168.1.6:5000', '/employees', queryParams); // adjust if needed

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((json) => Employee.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load employees: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching employees: $e');
    }
  }

  //  Add Employee
  static Future<http.Response> addEmployee(String name, String id, String role) async {
    final url = Uri.parse('$baseUrl/employees');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'id': id,
        'role': role,
      }),
    );
    return response;
  }

  // Delete Employee
  static Future<bool> deleteEmployee(String mongoid) async {
    final url = Uri.parse('$baseUrl/employees/$mongoid');
    final response = await http.delete(url);
    return response.statusCode == 200;
  }

  // Submit Leave Request
  static Future<bool> submitLeave({
    required String name,
    required String fromDate,
    required String toDate,
    required String reason,
  }) async {
    final url = Uri.parse('$baseUrl/leaves');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'fromDate': fromDate,
        'toDate': toDate,
        'reason': reason,
      }),
    );

    return response.statusCode == 201;
  }

  //  Get Leave Requests (Admin)
  static Future<List<LeaveRequest>> getLeaveRequests() async {
    final url = Uri.parse('$baseUrl/leaves');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => LeaveRequest.fromJson(json)).toList();
    } else {
      throw Exception('Failed to fetch leave requests');
    }
  }

  //  Update Leave Status
  static Future<bool> updateLeaveStatus(String id, String status) async {
    final url = Uri.parse('$baseUrl/leaves/$id');
    final response = await http.patch(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'status': status}),
    );

    return response.statusCode == 200;
  }
}
