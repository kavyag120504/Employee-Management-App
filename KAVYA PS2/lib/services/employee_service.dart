// lib/services/employee_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/employee.dart';
import '../models/leave_request.dart';
import '../models/dashboard_stats.dart';
import 'auth_service.dart';

class ServiceResult {
  final bool success;
  final String? message;
  final dynamic data;

  ServiceResult({
    required this.success,
    this.message,
    this.data,
  });
}

class EmployeeService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService;

  EmployeeService(this._authService);

  // ADDED: Method to get employee by UID
  Future<Employee> getEmployeeByUid(String uid) async {
    try {
      final DocumentSnapshot doc = await _firestore.collection('employees').doc(uid).get();
      if (!doc.exists) {
        throw Exception('Employee not found');
      }
      return Employee.fromMapWithId(doc.data() as Map<String, dynamic>, doc.id);
    } catch (e) {
      throw Exception('Failed to fetch employee: $e');
    }
  }

  // ADDED: Method to create employee (for admin)
  Future<ServiceResult> createEmployee(Employee employee) async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        return ServiceResult(success: false, message: 'No authenticated user');
      }

      // Check if user is admin
      final userProfile = await getEmployeeProfile(user.uid);
      if (!userProfile.success || userProfile.data['isAdmin'] != true) {
        return ServiceResult(success: false, message: 'Access denied: Admin privileges required');
      }

      final employeeData = employee.toMap();
      employeeData['createdAt'] = FieldValue.serverTimestamp();
      employeeData['updatedAt'] = FieldValue.serverTimestamp();

      await _firestore
          .collection('employees')
          .doc(employee.id)
          .set(employeeData);

      return ServiceResult(
        success: true,
        message: 'Employee created successfully',
        data: employeeData,
      );
    } on FirebaseException catch (e) {
      return ServiceResult(success: false, message: _getFirestoreErrorMessage(e.code));
    } catch (e) {
      print('Error creating employee: $e');
      return ServiceResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // ADDED: Method to update employee (for admin)
  Future<ServiceResult> updateEmployee(Employee employee) async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        return ServiceResult(success: false, message: 'No authenticated user');
      }

      // Check if user is admin or updating own profile
      final userProfile = await getEmployeeProfile(user.uid);
      final isAdmin = userProfile.success && userProfile.data['isAdmin'] == true;
      final isOwn = employee.id == user.uid;

      if (!isAdmin && !isOwn) {
        return ServiceResult(success: false, message: 'Access denied');
      }

      final updateData = employee.toMap();
      updateData['updatedAt'] = FieldValue.serverTimestamp();

      await _firestore
          .collection('employees')
          .doc(employee.id)
          .update(updateData);

      return ServiceResult(
        success: true,
        message: 'Employee updated successfully',
        data: updateData,
      );
    } on FirebaseException catch (e) {
      return ServiceResult(success: false, message: _getFirestoreErrorMessage(e.code));
    } catch (e) {
      print('Error updating employee: $e');
      return ServiceResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // ADDED: Method to delete employee (for admin)
  Future<ServiceResult> deleteEmployee(String employeeId) async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        return ServiceResult(success: false, message: 'No authenticated user');
      }

      // Check if user is admin
      final userProfile = await getEmployeeProfile(user.uid);
      if (!userProfile.success || userProfile.data['isAdmin'] != true) {
        return ServiceResult(success: false, message: 'Access denied: Admin privileges required');
      }

      // Don't allow admin to delete themselves
      if (employeeId == user.uid) {
        return ServiceResult(success: false, message: 'Cannot delete your own profile');
      }

      await deleteEmployeeProfile(employeeId);

      return ServiceResult(
        success: true,
        message: 'Employee deleted successfully',
      );
    } on FirebaseException catch (e) {
      return ServiceResult(success: false, message: _getFirestoreErrorMessage(e.code));
    } catch (e) {
      print('Error deleting employee: $e');
      return ServiceResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // ADDED: Method to update leave request
  Future<ServiceResult> updateLeaveRequest(LeaveRequest leaveRequest) async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        return ServiceResult(success: false, message: 'No authenticated user');
      }

      // Check if user is admin or owns the request
      final userProfile = await getEmployeeProfile(user.uid);
      final isAdmin = userProfile.success && userProfile.data['isAdmin'] == true;
      final isOwner = leaveRequest.employeeId == user.uid;

      if (!isAdmin && !isOwner) {
        return ServiceResult(success: false, message: 'Access denied');
      }

      final updateData = leaveRequest.toMap();
      updateData['updatedAt'] = FieldValue.serverTimestamp();

      await _firestore
          .collection('leaveRequests')
          .doc(leaveRequest.id)
          .update(updateData);

      return ServiceResult(
        success: true,
        message: 'Leave request updated successfully',
        data: updateData,
      );
    } on FirebaseException catch (e) {
      return ServiceResult(success: false, message: _getFirestoreErrorMessage(e.code));
    } catch (e) {
      print('Error updating leave request: $e');
      return ServiceResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // ADDED: Method to get user stats (for dashboard)
  Future<DashboardStats?> getUserStats(String uid) async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        return null;
      }

      // Get employee profile
      final employeeResult = await getEmployeeProfile(uid);
      if (!employeeResult.success) {
        return null;
      }

      // Get leave balance
      final leaveBalanceResult = await getEmployeeLeaveBalance(uid);
      final leaveBalance = leaveBalanceResult.success ? leaveBalanceResult.data as Map<String, dynamic> : null;

      // Get pending requests count
      final pendingResult = await getPendingLeaveRequestsCount();
      final pendingRequests = pendingResult.success ? pendingResult.data as int : 0;

      // Calculate attendance this month (placeholder - implement based on your attendance system)
      final attendanceThisMonth = 20; // Placeholder value

      return DashboardStats(
        totalEmployees: 1, // Not relevant for employee stats
        totalLeaveRequests: 0, // Not relevant for employee stats
        pendingRequests: 0, // Not relevant for employee stats
        approvedRequests: 0, // Not relevant for employee stats
        rejectedRequests: 0, // Not relevant for employee stats
        departmentCounts: {}, // Not relevant for employee stats
        employeeLeaveBalance: leaveBalance?['remainingBalance'] ?? 0,
        employeeUsedLeaves: leaveBalance?['usedDays'] ?? 0,
        employeeAttendanceThisMonth: attendanceThisMonth,
        employeePendingRequests: pendingRequests,
      );
    } catch (e) {
      print('Error getting user stats: $e');
      return null;
    }
  }

  // Get all employees as List<Employee> objects
  Future<List<Employee>> getAllEmployeesAsObjects() async {
    try {
      final QuerySnapshot snapshot = await _firestore.collection('employees').get();
      return snapshot.docs.map((doc) => Employee.fromMapWithId(doc.data() as Map<String, dynamic>, doc.id)).toList();
    } catch (e) {
      throw Exception('Failed to fetch employees: $e');
    }
  }

  // Modified getAllLeaveRequests to return List<LeaveRequest>
  Future<List<LeaveRequest>> getAllLeaveRequestsAsObjects() async {
    try {
      final result = await getAllLeaveRequests();
      if (result.success && result.data != null) {
        final List<dynamic> requestData = result.data as List<dynamic>;
        return requestData.map((data) {
          final requestMap = data as Map<String, dynamic>;
          return LeaveRequest.fromMap(requestMap['id'] ?? '', requestMap);
        }).toList();
      }
      return [];
    } catch (e) {
      print('Error getting all leave requests as objects: $e');
      return [];
    }
  }

  // Create employee profile
  Future<ServiceResult> createEmployeeProfile(Map<String, dynamic> employeeData) async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        return ServiceResult(success: false, message: 'No authenticated user');
      }

      // Add metadata
      employeeData['createdAt'] = FieldValue.serverTimestamp();
      employeeData['updatedAt'] = FieldValue.serverTimestamp();
      employeeData['uid'] = user.uid;

      await _firestore
          .collection('employees')
          .doc(user.uid)
          .set(employeeData);

      return ServiceResult(
        success: true,
        message: 'Employee profile created successfully',
        data: employeeData,
      );
    } on FirebaseException catch (e) {
      return ServiceResult(success: false, message: _getFirestoreErrorMessage(e.code));
    } catch (e) {
      print('Error creating employee profile: $e');
      return ServiceResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // Get employee profile
  Future<ServiceResult> getEmployeeProfile(String uid) async {
    try {
      final doc = await _firestore
          .collection('employees')
          .doc(uid)
          .get();

      if (!doc.exists) {
        return ServiceResult(success: false, message: 'Employee profile not found');
      }

      final data = doc.data() as Map<String, dynamic>;

      return ServiceResult(
        success: true,
        message: 'Employee profile retrieved successfully',
        data: data,
      );
    } on FirebaseException catch (e) {
      return ServiceResult(success: false, message: _getFirestoreErrorMessage(e.code));
    } catch (e) {
      print('Error getting employee profile: $e');
      return ServiceResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // Update employee profile
  Future<ServiceResult> updateEmployeeProfile(Map<String, dynamic> updateData) async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        return ServiceResult(success: false, message: 'No authenticated user');
      }

      updateData['updatedAt'] = FieldValue.serverTimestamp();

      await _firestore
          .collection('employees')
          .doc(user.uid)
          .update(updateData);

      return ServiceResult(
        success: true,
        message: 'Employee profile updated successfully',
        data: updateData,
      );
    } on FirebaseException catch (e) {
      return ServiceResult(success: false, message: _getFirestoreErrorMessage(e.code));
    } catch (e) {
      print('Error updating employee profile: $e');
      return ServiceResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // Get all employees (Admin only)
  Future<ServiceResult> getAllEmployees() async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        return ServiceResult(success: false, message: 'No authenticated user');
      }

      // Check if user is admin
      final userProfile = await getEmployeeProfile(user.uid);
      if (!userProfile.success || userProfile.data['isAdmin'] != true) {
        return ServiceResult(success: false, message: 'Access denied: Admin privileges required');
      }

      final querySnapshot = await _firestore
          .collection('employees')
          .orderBy('fullName')
          .get();

      final employees = querySnapshot.docs
          .map((doc) => {
        'id': doc.id,
        ...doc.data(),
      })
          .toList();

      return ServiceResult(
        success: true,
        message: 'Employees retrieved successfully',
        data: employees,
      );
    } on FirebaseException catch (e) {
      return ServiceResult(success: false, message: _getFirestoreErrorMessage(e.code));
    } catch (e) {
      print('Error getting all employees: $e');
      return ServiceResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // Get dashboard statistics (Admin only)
  Future<ServiceResult> getDashboardStats() async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        return ServiceResult(success: false, message: 'No authenticated user');
      }

      // Check if user is admin
      final userProfile = await getEmployeeProfile(user.uid);
      if (!userProfile.success || userProfile.data['isAdmin'] != true) {
        return ServiceResult(success: false, message: 'Access denied: Admin privileges required');
      }

      // Get total employees count
      final employeesSnapshot = await _firestore.collection('employees').get();
      final totalEmployees = employeesSnapshot.docs.length;

      // Get leave requests counts
      final leaveRequestsSnapshot = await _firestore.collection('leaveRequests').get();
      final totalLeaveRequests = leaveRequestsSnapshot.docs.length;

      final pendingRequests = leaveRequestsSnapshot.docs
          .where((doc) => doc.data()['status'] == 'pending')
          .length;

      final approvedRequests = leaveRequestsSnapshot.docs
          .where((doc) => doc.data()['status'] == 'approved')
          .length;

      final rejectedRequests = leaveRequestsSnapshot.docs
          .where((doc) => doc.data()['status'] == 'rejected')
          .length;

      // Get department-wise employee count
      final departmentCounts = <String, int>{};
      for (final doc in employeesSnapshot.docs) {
        final dept = doc.data()['department'] as String? ?? 'Unknown';
        departmentCounts[dept] = (departmentCounts[dept] ?? 0) + 1;
      }

      final stats = {
        'totalEmployees': totalEmployees,
        'totalLeaveRequests': totalLeaveRequests,
        'pendingRequests': pendingRequests,
        'approvedRequests': approvedRequests,
        'rejectedRequests': rejectedRequests,
        'departmentCounts': departmentCounts,
      };

      return ServiceResult(
        success: true,
        message: 'Dashboard statistics retrieved successfully',
        data: stats,
      );
    } on FirebaseException catch (e) {
      return ServiceResult(success: false, message: _getFirestoreErrorMessage(e.code));
    } catch (e) {
      print('Error getting dashboard stats: $e');
      return ServiceResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // Search employees (Admin only)
  Future<ServiceResult> searchEmployees(String searchTerm) async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        return ServiceResult(success: false, message: 'No authenticated user');
      }

      // Check if user is admin
      final userProfile = await getEmployeeProfile(user.uid);
      if (!userProfile.success || userProfile.data['isAdmin'] != true) {
        return ServiceResult(success: false, message: 'Access denied: Admin privileges required');
      }

      // Note: Firestore doesn't support full-text search natively
      // For production, consider using Algolia or implement client-side filtering
      final querySnapshot = await _firestore
          .collection('employees')
          .get();

      final searchTermLower = searchTerm.toLowerCase();
      final filteredEmployees = querySnapshot.docs
          .where((doc) {
        final data = doc.data();
        final fullName = (data['fullName'] as String? ?? '').toLowerCase();
        final email = (data['email'] as String? ?? '').toLowerCase();
        final employeeId = (data['employeeId'] as String? ?? '').toLowerCase();
        final department = (data['department'] as String? ?? '').toLowerCase();

        return fullName.contains(searchTermLower) ||
            email.contains(searchTermLower) ||
            employeeId.contains(searchTermLower) ||
            department.contains(searchTermLower);
      })
          .map((doc) => {
        'id': doc.id,
        ...doc.data(),
      })
          .toList();

      return ServiceResult(
        success: true,
        message: 'Search completed successfully',
        data: filteredEmployees,
      );
    } on FirebaseException catch (e) {
      return ServiceResult(success: false, message: _getFirestoreErrorMessage(e.code));
    } catch (e) {
      print('Error searching employees: $e');
      return ServiceResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // Update employee role/permissions (Admin only)
  Future<ServiceResult> updateEmployeeRole(String employeeId, String newRole) async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        return ServiceResult(success: false, message: 'No authenticated user');
      }

      // Check if user is admin
      final userProfile = await getEmployeeProfile(user.uid);
      if (!userProfile.success || userProfile.data['isAdmin'] != true) {
        return ServiceResult(success: false, message: 'Access denied: Admin privileges required');
      }

      // Don't allow admin to remove their own admin privileges
      if (employeeId == user.uid && newRole != 'Admin') {
        return ServiceResult(success: false, message: 'Cannot remove your own admin privileges');
      }

      final updateData = {
        'role': newRole,
        'isAdmin': newRole == 'Admin',
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _firestore
          .collection('employees')
          .doc(employeeId)
          .update(updateData);

      return ServiceResult(
        success: true,
        message: 'Employee role updated successfully',
      );
    } on FirebaseException catch (e) {
      return ServiceResult(success: false, message: _getFirestoreErrorMessage(e.code));
    } catch (e) {
      print('Error updating employee role: $e');
      return ServiceResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // Create leave request
  Future<ServiceResult> createLeaveRequest(Map<String, dynamic> leaveData) async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        return ServiceResult(success: false, message: 'No authenticated user');
      }

      // Get employee profile
      final profileResult = await getEmployeeProfile(user.uid);
      if (!profileResult.success) {
        return ServiceResult(success: false, message: 'Employee profile not found');
      }

      final profile = profileResult.data;

      // Add metadata to leave request
      leaveData['employeeId'] = user.uid;
      leaveData['employeeName'] = profile['fullName'];
      leaveData['employeeEmail'] = profile['email'];
      leaveData['department'] = profile['department'];
      leaveData['status'] = 'pending';
      // Normalize optional fields: remove nulls/empties
      leaveData.removeWhere((key, value) => value == null);

      leaveData['requestDate'] = FieldValue.serverTimestamp();
      leaveData['createdAt'] = FieldValue.serverTimestamp();
      leaveData['updatedAt'] = FieldValue.serverTimestamp();

      final docRef = await _firestore
          .collection('leaveRequests')
          .add(leaveData);

      return ServiceResult(
        success: true,
        message: 'Leave request submitted successfully',
        data: {'id': docRef.id, ...leaveData},
      );
    } on FirebaseException catch (e) {
      return ServiceResult(success: false, message: _getFirestoreErrorMessage(e.code));
    } catch (e) {
      print('Error creating leave request: $e');
      return ServiceResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // Get user's leave requests
  Future<ServiceResult> getUserLeaveRequests() async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        return ServiceResult(success: false, message: 'No authenticated user');
      }

      final querySnapshot = await _firestore
          .collection('leaveRequests')
          .where('employeeId', isEqualTo: user.uid)
          .get();

      final leaveRequests = querySnapshot.docs
          .map((doc) => {
        'id': doc.id,
        ...doc.data(),
      })
          .toList();

      // Client-side sort by requestDate desc to avoid index requirement
      leaveRequests.sort((a, b) {
        final ad = a['requestDate'];
        final bd = b['requestDate'];
        DateTime at;
        DateTime bt;
        if (ad is Timestamp) {
          at = ad.toDate();
        } else {
          at = DateTime.tryParse(ad?.toString() ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
        }
        if (bd is Timestamp) {
          bt = bd.toDate();
        } else {
          bt = DateTime.tryParse(bd?.toString() ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
        }
        return bt.compareTo(at);
      });

      return ServiceResult(
        success: true,
        message: 'Leave requests retrieved successfully',
        data: leaveRequests,
      );
    } on FirebaseException catch (e) {
      return ServiceResult(success: false, message: _getFirestoreErrorMessage(e.code));
    } catch (e) {
      print('Error getting user leave requests: $e');
      return ServiceResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // Get all leave requests (Admin only)
  Future<ServiceResult> getAllLeaveRequests() async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        return ServiceResult(success: false, message: 'No authenticated user');
      }

      // Check if user is admin
      final userProfile = await getEmployeeProfile(user.uid);
      if (!userProfile.success || userProfile.data['isAdmin'] != true) {
        return ServiceResult(success: false, message: 'Access denied: Admin privileges required');
      }

      final querySnapshot = await _firestore
          .collection('leaveRequests')
          .orderBy('requestDate', descending: true)
          .get();

      final leaveRequests = querySnapshot.docs
          .map((doc) => {
        'id': doc.id,
        ...doc.data(),
      })
          .toList();

      return ServiceResult(
        success: true,
        message: 'All leave requests retrieved successfully',
        data: leaveRequests,
      );
    } on FirebaseException catch (e) {
      return ServiceResult(success: false, message: _getFirestoreErrorMessage(e.code));
    } catch (e) {
      print('Error getting all leave requests: $e');
      return ServiceResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // Update leave request status (Admin only)
  Future<ServiceResult> updateLeaveRequestStatus(
      String requestId,
      String status,
      String? adminComments,
      ) async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        return ServiceResult(success: false, message: 'No authenticated user');
      }

      // Check if user is admin
      final userProfile = await getEmployeeProfile(user.uid);
      if (!userProfile.success || userProfile.data['isAdmin'] != true) {
        return ServiceResult(success: false, message: 'Access denied: Admin privileges required');
      }

      final updateData = {
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
        'reviewedBy': userProfile.data['fullName'],
        'reviewedAt': FieldValue.serverTimestamp(),
      };

      if (adminComments != null && adminComments.isNotEmpty) {
        updateData['adminComments'] = adminComments;
      }

      await _firestore
          .collection('leaveRequests')
          .doc(requestId)
          .update(updateData);

      return ServiceResult(
        success: true,
        message: 'Leave request status updated successfully',
      );
    } on FirebaseException catch (e) {
      return ServiceResult(success: false, message: _getFirestoreErrorMessage(e.code));
    } catch (e) {
      print('Error updating leave request status: $e');
      return ServiceResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // Get pending leave requests count for current user
  Future<ServiceResult> getPendingLeaveRequestsCount() async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        return ServiceResult(success: false, message: 'No authenticated user');
      }

      final querySnapshot = await _firestore
          .collection('leaveRequests')
          .where('employeeId', isEqualTo: user.uid)
          .where('status', isEqualTo: 'pending')
          .get();

      return ServiceResult(
        success: true,
        message: 'Pending requests count retrieved successfully',
        data: querySnapshot.docs.length,
      );
    } on FirebaseException catch (e) {
      return ServiceResult(success: false, message: _getFirestoreErrorMessage(e.code));
    } catch (e) {
      print('Error getting pending requests count: $e');
      return ServiceResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // Get employees by department
  Future<ServiceResult> getEmployeesByDepartment(String department) async {
    try {
      final querySnapshot = await _firestore
          .collection('employees')
          .where('department', isEqualTo: department)
          .orderBy('fullName')
          .get();

      final employees = querySnapshot.docs
          .map((doc) => {
        'id': doc.id,
        ...doc.data(),
      })
          .toList();

      return ServiceResult(
        success: true,
        message: 'Employees retrieved successfully',
        data: employees,
      );
    } on FirebaseException catch (e) {
      return ServiceResult(success: false, message: _getFirestoreErrorMessage(e.code));
    } catch (e) {
      print('Error getting employees by department: $e');
      return ServiceResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // Delete leave request (User can delete their own pending requests)
  Future<ServiceResult> deleteLeaveRequest(String requestId) async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        return ServiceResult(success: false, message: 'No authenticated user');
      }

      // Get the leave request to check ownership and status
      final doc = await _firestore
          .collection('leaveRequests')
          .doc(requestId)
          .get();

      if (!doc.exists) {
        return ServiceResult(success: false, message: 'Leave request not found');
      }

      final requestData = doc.data() as Map<String, dynamic>;

      // Check if user owns this request or is admin
      final userProfile = await getEmployeeProfile(user.uid);
      final isAdmin = userProfile.success && userProfile.data['isAdmin'] == true;
      final isOwner = requestData['employeeId'] == user.uid;

      if (!isOwner && !isAdmin) {
        return ServiceResult(success: false, message: 'Access denied');
      }

      // Only allow deletion of pending requests unless admin
      if (!isAdmin && requestData['status'] != 'pending') {
        return ServiceResult(success: false, message: 'Can only delete pending requests');
      }

      await _firestore
          .collection('leaveRequests')
          .doc(requestId)
          .delete();

      return ServiceResult(
        success: true,
        message: 'Leave request deleted successfully',
      );
    } on FirebaseException catch (e) {
      return ServiceResult(success: false, message: _getFirestoreErrorMessage(e.code));
    } catch (e) {
      print('Error deleting leave request: $e');
      return ServiceResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // Real-time stream for user's leave requests
  Stream<List<Map<String, dynamic>>> getUserLeaveRequestsStream() {
    final user = _authService.currentUser;
    if (user == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('leaveRequests')
        .where('employeeId', isEqualTo: user.uid)
        .snapshots()
        .map((snapshot) {
          final items = snapshot.docs.map((doc) => {
            'id': doc.id,
            ...doc.data(),
          }).toList();
          // Sort by requestDate desc safely on client to avoid composite index needs
          items.sort((a, b) {
            final ad = a['requestDate'];
            final bd = b['requestDate'];
            DateTime at;
            DateTime bt;
            if (ad is Timestamp) {
              at = ad.toDate();
            } else {
              at = DateTime.tryParse(ad?.toString() ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
            }
            if (bd is Timestamp) {
              bt = bd.toDate();
            } else {
              bt = DateTime.tryParse(bd?.toString() ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
            }
            return bt.compareTo(at);
          });
          return items;
        });
  }

  // Real-time stream for all leave requests (Admin only)
  Stream<List<Map<String, dynamic>>> getAllLeaveRequestsStream() {
    return _firestore
        .collection('leaveRequests')
        .orderBy('requestDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => {
      'id': doc.id,
      ...doc.data(),
    })
        .toList());
  }

  // Real-time stream for employees (Admin only)
  Stream<List<Map<String, dynamic>>> getAllEmployeesStream() {
    return _firestore
        .collection('employees')
        .orderBy('fullName')
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => {
      'id': doc.id,
      ...doc.data(),
    })
        .toList());
  }

  // Real-time stream for dashboard stats (Admin only)
  Stream<Map<String, dynamic>> getDashboardStatsStream() {
    return _firestore
        .collection('leaveRequests')
        .snapshots()
        .asyncMap((leaveSnapshot) async {
      try {
        // Get employees snapshot
        final employeesSnapshot = await _firestore.collection('employees').get();
        final totalEmployees = employeesSnapshot.docs.length;

        final totalLeaveRequests = leaveSnapshot.docs.length;

        final pendingRequests = leaveSnapshot.docs
            .where((doc) => doc.data()['status'] == 'pending')
            .length;

        final approvedRequests = leaveSnapshot.docs
            .where((doc) => doc.data()['status'] == 'approved')
            .length;

        final rejectedRequests = leaveSnapshot.docs
            .where((doc) => doc.data()['status'] == 'rejected')
            .length;

        // Get department-wise employee count
        final departmentCounts = <String, int>{};
        for (final doc in employeesSnapshot.docs) {
          final dept = doc.data()['department'] as String? ?? 'Unknown';
          departmentCounts[dept] = (departmentCounts[dept] ?? 0) + 1;
        }

        return {
          'totalEmployees': totalEmployees,
          'totalLeaveRequests': totalLeaveRequests,
          'pendingRequests': pendingRequests,
          'approvedRequests': approvedRequests,
          'rejectedRequests': rejectedRequests,
          'departmentCounts': departmentCounts,
        };
      } catch (e) {
        print('Error in dashboard stats stream: $e');
        return <String, dynamic>{};
      }
    });
  }

  // Get leave requests by status (Admin only)
  Future<ServiceResult> getLeaveRequestsByStatus(String status) async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        return ServiceResult(success: false, message: 'No authenticated user');
      }

      // Check if user is admin
      final userProfile = await getEmployeeProfile(user.uid);
      if (!userProfile.success || userProfile.data['isAdmin'] != true) {
        return ServiceResult(success: false, message: 'Access denied: Admin privileges required');
      }

      final querySnapshot = await _firestore
          .collection('leaveRequests')
          .where('status', isEqualTo: status)
          .orderBy('requestDate', descending: true)
          .get();

      final leaveRequests = querySnapshot.docs
          .map((doc) => {
        'id': doc.id,
        ...doc.data(),
      })
          .toList();

      return ServiceResult(
        success: true,
        message: 'Leave requests retrieved successfully',
        data: leaveRequests,
      );
    } on FirebaseException catch (e) {
      return ServiceResult(success: false, message: _getFirestoreErrorMessage(e.code));
    } catch (e) {
      print('Error getting leave requests by status: $e');
      return ServiceResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // Bulk update leave request status (Admin only)
  Future<ServiceResult> bulkUpdateLeaveRequestStatus(
      List<String> requestIds,
      String status,
      String? adminComments,
      ) async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        return ServiceResult(success: false, message: 'No authenticated user');
      }

      // Check if user is admin
      final userProfile = await getEmployeeProfile(user.uid);
      if (!userProfile.success || userProfile.data['isAdmin'] != true) {
        return ServiceResult(success: false, message: 'Access denied: Admin privileges required');
      }

      final batch = _firestore.batch();

      final updateData = {
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
        'reviewedBy': userProfile.data['fullName'],
        'reviewedAt': FieldValue.serverTimestamp(),
      };

      if (adminComments != null && adminComments.isNotEmpty) {
        updateData['adminComments'] = adminComments;
      }

      for (final requestId in requestIds) {
        final docRef = _firestore.collection('leaveRequests').doc(requestId);
        batch.update(docRef, updateData);
      }

      await batch.commit();

      return ServiceResult(
        success: true,
        message: 'Leave requests updated successfully',
      );
    } on FirebaseException catch (e) {
      return ServiceResult(success: false, message: _getFirestoreErrorMessage(e.code));
    } catch (e) {
      print('Error bulk updating leave requests: $e');
      return ServiceResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // Get employee leave balance
  Future<ServiceResult> getEmployeeLeaveBalance(String employeeId) async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        return ServiceResult(success: false, message: 'No authenticated user');
      }

      // Check if requesting own balance or is admin
      final userProfile = await getEmployeeProfile(user.uid);
      final isAdmin = userProfile.success && userProfile.data['isAdmin'] == true;
      final isOwn = employeeId == user.uid;

      if (!isOwn && !isAdmin) {
        return ServiceResult(success: false, message: 'Access denied');
      }

      // Get employee profile for leave balance
      final employeeProfile = await getEmployeeProfile(employeeId);
      if (!employeeProfile.success) {
        return ServiceResult(success: false, message: 'Employee not found');
      }

      // Calculate used leave days this year
      final currentYear = DateTime.now().year;
      final startOfYear = DateTime(currentYear, 1, 1);
      final endOfYear = DateTime(currentYear, 12, 31);

      final leaveRequestsSnapshot = await _firestore
          .collection('leaveRequests')
          .where('employeeId', isEqualTo: employeeId)
          .where('status', isEqualTo: 'approved')
          .where('startDate', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfYear))
          .where('startDate', isLessThanOrEqualTo: Timestamp.fromDate(endOfYear))
          .get();

      int usedLeaveDays = 0;
      for (final doc in leaveRequestsSnapshot.docs) {
        final data = doc.data();
        usedLeaveDays += (data['totalDays'] as int? ?? 0);
      }

      final totalLeaveBalance = employeeProfile.data['leaveBalance'] as int? ?? 30;
      final remainingBalance = totalLeaveBalance - usedLeaveDays;

      final leaveBalance = {
        'totalBalance': totalLeaveBalance,
        'usedDays': usedLeaveDays,
        'remainingBalance': remainingBalance,
        'year': currentYear,
      };

      return ServiceResult(
        success: true,
        message: 'Leave balance retrieved successfully',
        data: leaveBalance,
      );
    } on FirebaseException catch (e) {
      return ServiceResult(success: false, message: _getFirestoreErrorMessage(e.code));
    } catch (e) {
      print('Error getting leave balance: $e');
      return ServiceResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // Delete employee profile (Admin only)
  Future<ServiceResult> deleteEmployeeProfile(String employeeId) async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        return ServiceResult(success: false, message: 'No authenticated user');
      }

      // Check if user is admin
      final userProfile = await getEmployeeProfile(user.uid);
      if (!userProfile.success || userProfile.data['isAdmin'] != true) {
        return ServiceResult(success: false, message: 'Access denied: Admin privileges required');
      }

      // Don't allow admin to delete themselves
      if (employeeId == user.uid) {
        return ServiceResult(success: false, message: 'Cannot delete your own profile');
      }

      // Delete employee profile and related leave requests
      final batch = _firestore.batch();

      // Delete employee profile
      batch.delete(_firestore.collection('employees').doc(employeeId));

      // Delete all leave requests for this employee
      final leaveRequestsSnapshot = await _firestore
          .collection('leaveRequests')
          .where('employeeId', isEqualTo: employeeId)
          .get();

      for (final doc in leaveRequestsSnapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();

      return ServiceResult(
        success: true,
        message: 'Employee profile deleted successfully',
      );
    } on FirebaseException catch (e) {
      return ServiceResult(success: false, message: _getFirestoreErrorMessage(e.code));
    } catch (e) {
      print('Error deleting employee profile: $e');
      return ServiceResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // Get Firestore error message
  String _getFirestoreErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'permission-denied':
        return 'Access denied. You don\'t have permission to perform this action.';
      case 'not-found':
        return 'The requested document was not found.';
      case 'already-exists':
        return 'The document already exists.';
      case 'resource-exhausted':
        return 'Too many requests. Please try again later.';
      case 'failed-precondition':
        return 'The operation failed due to a precondition.';
      case 'aborted':
        return 'The operation was aborted due to a conflict.';
      case 'out-of-range':
        return 'The operation was attempted past the valid range.';
      case 'unimplemented':
        return 'This operation is not implemented or supported.';
      case 'internal':
        return 'Internal server error. Please try again.';
      case 'unavailable':
        return 'Service temporarily unavailable. Please try again.';
      case 'data-loss':
        return 'Data loss or corruption detected.';
      case 'unauthenticated':
        return 'You must be authenticated to perform this action.';
      case 'invalid-argument':
        return 'Invalid data provided.';
      case 'deadline-exceeded':
        return 'Operation timeout. Please try again.';
      case 'cancelled':
        return 'Operation was cancelled.';
      default:
        return 'A database error occurred. Please try again.';
    }
  }
}