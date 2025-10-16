// lib/models/dashboard_stats.dart
class DashboardStats {
  final int totalEmployees;
  final int totalLeaveRequests;
  final int pendingRequests;
  final int approvedRequests;
  final int rejectedRequests;
  final Map<String, int> departmentCounts;
  final int employeeLeaveBalance;
  final int employeeUsedLeaves;
  final int employeeAttendanceThisMonth;
  final int employeePendingRequests;

  DashboardStats({
    required this.totalEmployees,
    required this.totalLeaveRequests,
    required this.pendingRequests,
    required this.approvedRequests,
    required this.rejectedRequests,
    required this.departmentCounts,
    this.employeeLeaveBalance = 0,
    this.employeeUsedLeaves = 0,
    this.employeeAttendanceThisMonth = 0,
    this.employeePendingRequests = 0,
  }) : assert(totalEmployees >= 0, 'Total employees cannot be negative'),
        assert(totalLeaveRequests >= 0, 'Total leave requests cannot be negative'),
        assert(pendingRequests >= 0, 'Pending requests cannot be negative'),
        assert(approvedRequests >= 0, 'Approved requests cannot be negative'),
        assert(rejectedRequests >= 0, 'Rejected requests cannot be negative'),
        assert(pendingRequests + approvedRequests + rejectedRequests <= totalLeaveRequests,
        'Sum of status-specific requests cannot exceed total requests');

  // Default constructor with zero values
  DashboardStats.empty()
      : totalEmployees = 0,
        totalLeaveRequests = 0,
        pendingRequests = 0,
        approvedRequests = 0,
        rejectedRequests = 0,
        departmentCounts = <String, int>{},
        employeeLeaveBalance = 0,
        employeeUsedLeaves = 0,
        employeeAttendanceThisMonth = 0,
        employeePendingRequests = 0;

  factory DashboardStats.fromMap(Map<String, dynamic> map) {
    try {
      // Safely extract values with null checks and type validation
      final totalEmployees = _safeIntExtraction(map['totalEmployees']);
      final totalLeaveRequests = _safeIntExtraction(map['totalLeaveRequests']);
      final pendingRequests = _safeIntExtraction(map['pendingRequests']);
      final approvedRequests = _safeIntExtraction(map['approvedRequests']);
      final rejectedRequests = _safeIntExtraction(map['rejectedRequests']);

      // Safely extract department counts
      final departmentCounts = _safeDepartmentCountsExtraction(map['departmentCounts']);

      // Safely extract employee-specific stats
      final employeeLeaveBalance = _safeIntExtraction(map['employeeLeaveBalance']);
      final employeeUsedLeaves = _safeIntExtraction(map['employeeUsedLeaves']);
      final employeeAttendanceThisMonth = _safeIntExtraction(map['employeeAttendanceThisMonth']);
      final employeePendingRequests = _safeIntExtraction(map['employeePendingRequests']);

      return DashboardStats(
        totalEmployees: totalEmployees,
        totalLeaveRequests: totalLeaveRequests,
        pendingRequests: pendingRequests,
        approvedRequests: approvedRequests,
        rejectedRequests: rejectedRequests,
        departmentCounts: departmentCounts,
        employeeLeaveBalance: employeeLeaveBalance,
        employeeUsedLeaves: employeeUsedLeaves,
        employeeAttendanceThisMonth: employeeAttendanceThisMonth,
        employeePendingRequests: employeePendingRequests,
      );
    } catch (e) {
      // Return empty stats if parsing fails
      print('Error parsing DashboardStats from map: $e');
      return DashboardStats.empty();
    }
  }

  // Helper method for safe integer extraction
  static int _safeIntExtraction(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value < 0 ? 0 : value;
    if (value is double) return value < 0 ? 0 : value.round();
    if (value is String) {
      final parsed = int.tryParse(value);
      return parsed != null && parsed >= 0 ? parsed : 0;
    }
    return 0;
  }

  // Helper method for safe department counts extraction
  static Map<String, int> _safeDepartmentCountsExtraction(dynamic value) {
    if (value == null) return <String, int>{};

    try {
      if (value is Map) {
        final result = <String, int>{};
        value.forEach((key, val) {
          if (key != null && val != null) {
            final stringKey = key.toString();
            final intVal = _safeIntExtraction(val);
            if (stringKey.isNotEmpty) {
              result[stringKey] = intVal;
            }
          }
        });
        return result;
      }
    } catch (e) {
      print('Error parsing department counts: $e');
    }

    return <String, int>{};
  }

  Map<String, dynamic> toMap() {
    return {
      'totalEmployees': totalEmployees,
      'totalLeaveRequests': totalLeaveRequests,
      'pendingRequests': pendingRequests,
      'approvedRequests': approvedRequests,
      'rejectedRequests': rejectedRequests,
      'departmentCounts': Map<String, int>.from(departmentCounts),
      'employeeLeaveBalance': employeeLeaveBalance,
      'employeeUsedLeaves': employeeUsedLeaves,
      'employeeAttendanceThisMonth': employeeAttendanceThisMonth,
      'employeePendingRequests': employeePendingRequests,
    };
  }

  // Get approval rate percentage with error handling
  double get approvalRate {
    if (totalLeaveRequests <= 0) return 0.0;
    try {
      final rate = (approvedRequests / totalLeaveRequests) * 100;
      return rate.isNaN || rate.isInfinite ? 0.0 : rate;
    } catch (e) {
      print('Error calculating approval rate: $e');
      return 0.0;
    }
  }

  // Get rejection rate percentage with error handling
  double get rejectionRate {
    if (totalLeaveRequests <= 0) return 0.0;
    try {
      final rate = (rejectedRequests / totalLeaveRequests) * 100;
      return rate.isNaN || rate.isInfinite ? 0.0 : rate;
    } catch (e) {
      print('Error calculating rejection rate: $e');
      return 0.0;
    }
  }

  // Get pending rate percentage with error handling
  double get pendingRate {
    if (totalLeaveRequests <= 0) return 0.0;
    try {
      final rate = (pendingRequests / totalLeaveRequests) * 100;
      return rate.isNaN || rate.isInfinite ? 0.0 : rate;
    } catch (e) {
      print('Error calculating pending rate: $e');
      return 0.0;
    }
  }

  // Get processed requests count (approved + rejected)
  int get processedRequests => approvedRequests + rejectedRequests;

  // Get processed rate percentage
  double get processedRate {
    if (totalLeaveRequests <= 0) return 0.0;
    try {
      final rate = (processedRequests / totalLeaveRequests) * 100;
      return rate.isNaN || rate.isInfinite ? 0.0 : rate;
    } catch (e) {
      print('Error calculating processed rate: $e');
      return 0.0;
    }
  }

  // Check if data is valid
  bool get isValid {
    return totalEmployees >= 0 &&
        totalLeaveRequests >= 0 &&
        pendingRequests >= 0 &&
        approvedRequests >= 0 &&
        rejectedRequests >= 0 &&
        (pendingRequests + approvedRequests + rejectedRequests) <= totalLeaveRequests;
  }

  // Get total departments count
  int get totalDepartments => departmentCounts.keys.length;

  // Get largest department
  String? get largestDepartment {
    if (departmentCounts.isEmpty) return null;

    try {
      return departmentCounts.entries
          .reduce((a, b) => a.value > b.value ? a : b)
          .key;
    } catch (e) {
      print('Error finding largest department: $e');
      return null;
    }
  }

  // Get smallest department
  String? get smallestDepartment {
    if (departmentCounts.isEmpty) return null;

    try {
      return departmentCounts.entries
          .reduce((a, b) => a.value < b.value ? a : b)
          .key;
    } catch (e) {
      print('Error finding smallest department: $e');
      return null;
    }
  }

  // Get average employees per department
  double get averageEmployeesPerDepartment {
    if (departmentCounts.isEmpty || totalEmployees <= 0) return 0.0;

    try {
      final average = totalEmployees / departmentCounts.length;
      return average.isNaN || average.isInfinite ? 0.0 : average;
    } catch (e) {
      print('Error calculating average employees per department: $e');
      return 0.0;
    }
  }

  // Copy with method for immutable updates
  DashboardStats copyWith({
    int? totalEmployees,
    int? totalLeaveRequests,
    int? pendingRequests,
    int? approvedRequests,
    int? rejectedRequests,
    Map<String, int>? departmentCounts,
    int? employeeLeaveBalance,
    int? employeeUsedLeaves,
    int? employeeAttendanceThisMonth,
    int? employeePendingRequests,
  }) {
    return DashboardStats(
      totalEmployees: totalEmployees ?? this.totalEmployees,
      totalLeaveRequests: totalLeaveRequests ?? this.totalLeaveRequests,
      pendingRequests: pendingRequests ?? this.pendingRequests,
      approvedRequests: approvedRequests ?? this.approvedRequests,
      rejectedRequests: rejectedRequests ?? this.rejectedRequests,
      departmentCounts: departmentCounts ?? Map<String, int>.from(this.departmentCounts),
      employeeLeaveBalance: employeeLeaveBalance ?? this.employeeLeaveBalance,
      employeeUsedLeaves: employeeUsedLeaves ?? this.employeeUsedLeaves,
      employeeAttendanceThisMonth: employeeAttendanceThisMonth ?? this.employeeAttendanceThisMonth,
      employeePendingRequests: employeePendingRequests ?? this.employeePendingRequests,
    );
  }

  // Convert to JSON string
  String toJsonString() {
    try {
      return toMap().toString();
    } catch (e) {
      print('Error converting to JSON string: $e');
      return '{}';
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is DashboardStats &&
        other.totalEmployees == totalEmployees &&
        other.totalLeaveRequests == totalLeaveRequests &&
        other.pendingRequests == pendingRequests &&
        other.approvedRequests == approvedRequests &&
        other.rejectedRequests == rejectedRequests &&
        other.employeeLeaveBalance == employeeLeaveBalance &&
        other.employeeUsedLeaves == employeeUsedLeaves &&
        other.employeeAttendanceThisMonth == employeeAttendanceThisMonth &&
        other.employeePendingRequests == employeePendingRequests &&
        _mapEquals(other.departmentCounts, departmentCounts);
  }

  // Helper method for map equality check
  bool _mapEquals(Map<String, int> map1, Map<String, int> map2) {
    if (map1.length != map2.length) return false;

    for (final key in map1.keys) {
      if (!map2.containsKey(key) || map1[key] != map2[key]) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode {
    return Object.hash(
      totalEmployees,
      totalLeaveRequests,
      pendingRequests,
      approvedRequests,
      rejectedRequests,
      employeeLeaveBalance,
      employeeUsedLeaves,
      employeeAttendanceThisMonth,
      employeePendingRequests,
      departmentCounts.toString(),
    );
  }

  @override
  String toString() {
    return 'DashboardStats{\n'
        '  totalEmployees: $totalEmployees,\n'
        '  totalLeaveRequests: $totalLeaveRequests,\n'
        '  pendingRequests: $pendingRequests,\n'
        '  approvedRequests: $approvedRequests,\n'
        '  rejectedRequests: $rejectedRequests,\n'
        '  approvalRate: ${approvalRate.toStringAsFixed(1)}%,\n'
        '  departmentCounts: $departmentCounts,\n'
        '  employeeLeaveBalance: $employeeLeaveBalance,\n'
        '  employeeUsedLeaves: $employeeUsedLeaves,\n'
        '  employeeAttendanceThisMonth: $employeeAttendanceThisMonth,\n'
        '  employeePendingRequests: $employeePendingRequests,\n'
        '  isValid: $isValid\n'
        '}';
  }
}