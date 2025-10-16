// lib/models/leave_request.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

enum LeaveType {
  sick('Sick Leave'),
  vacation('Vacation Leave'),
  personal('Personal Leave'),
  emergency('Emergency Leave'),
  maternity('Maternity Leave'),
  paternity('Paternity Leave'),
  bereavement('Bereavement Leave'),
  casual('Casual Leave'),
  annual('Annual Leave'),
  other('Other');

  const LeaveType(this.displayName);
  final String displayName;

  static LeaveType fromString(String? value) {
    if (value == null || value.isEmpty) return LeaveType.other;

    try {
      return LeaveType.values.firstWhere(
            (type) => type.name.toLowerCase() == value.toLowerCase().trim(),
        orElse: () => LeaveType.other,
      );
    } catch (e) {
      print('Error parsing LeaveType from string "$value": $e');
      return LeaveType.other;
    }
  }

  // Get all leave type names for dropdowns
  static List<String> get allNames => LeaveType.values.map((e) => e.displayName).toList();

  // Get all leave type values for dropdowns
  static List<LeaveType> get allTypes => LeaveType.values;
}

enum LeaveStatus {
  pending('Pending'),
  approved('Approved'),
  rejected('Rejected'),
  cancelled('Cancelled');

  const LeaveStatus(this.displayName);
  final String displayName;

  static LeaveStatus fromString(String? value) {
    if (value == null || value.isEmpty) return LeaveStatus.pending;

    try {
      return LeaveStatus.values.firstWhere(
            (status) => status.name.toLowerCase() == value.toLowerCase().trim(),
        orElse: () => LeaveStatus.pending,
      );
    } catch (e) {
      print('Error parsing LeaveStatus from string "$value": $e');
      return LeaveStatus.pending;
    }
  }

  // Get all status names for dropdowns
  static List<String> get allNames => LeaveStatus.values.map((e) => e.displayName).toList();

  // Get all status values
  static List<LeaveStatus> get allStatuses => LeaveStatus.values;

  // Check if status can be modified by employee
  bool get canBeModifiedByEmployee => this == LeaveStatus.pending;

  // Check if status is final (approved/rejected/cancelled)
  bool get isFinal => this != LeaveStatus.pending;
}

class LeaveRequest {
  final String id;
  final String employeeId;
  final String employeeName;
  final String employeeEmail;
  final String department;
  final LeaveType leaveType;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;
  final LeaveStatus status;
  final String? adminComments;
  final DateTime requestDate;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isHalfDay;
  final double totalDays;
  final DateTime submittedDate;
  final DateTime? reviewedDate;

  LeaveRequest({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.employeeEmail,
    required this.department,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.status,
    this.adminComments,
    required this.requestDate,
    this.reviewedBy,
    this.reviewedAt,
    required this.createdAt,
    required this.updatedAt,
    this.isHalfDay = false,
    required this.totalDays,
    required this.submittedDate,
    this.reviewedDate,
  }) : assert(id.isNotEmpty, 'ID cannot be empty'),
        assert(employeeId.isNotEmpty, 'Employee ID cannot be empty'),
        assert(employeeName.isNotEmpty, 'Employee name cannot be empty'),
        assert(employeeEmail.isNotEmpty, 'Employee email cannot be empty'),
        assert(department.isNotEmpty, 'Department cannot be empty'),
        assert(reason.isNotEmpty, 'Reason cannot be empty'),
        assert(!startDate.isAfter(endDate), 'Start date cannot be after end date');

  // Factory constructor for creating from Firestore document
  factory LeaveRequest.fromMap(String id, Map<String, dynamic> map) {
    try {
      return LeaveRequest(
        id: _safeStringExtraction(id),
        employeeId: _safeStringExtraction(map['employeeId']),
        employeeName: _safeStringExtraction(map['employeeName']),
        employeeEmail: _safeStringExtraction(map['employeeEmail']),
        department: _safeStringExtraction(map['department']),
        leaveType: LeaveType.fromString(map['leaveType']),
        startDate: _parseDateTime(map['startDate']),
        endDate: _parseDateTime(map['endDate']),
        reason: _safeStringExtraction(map['reason']),
        status: LeaveStatus.fromString(map['status']),
        adminComments: _safeStringExtractionNullable(map['adminComments']),
        requestDate: _parseDateTime(map['requestDate']),
        reviewedBy: _safeStringExtractionNullable(map['reviewedBy']),
        reviewedAt: map['reviewedAt'] != null ? _parseDateTime(map['reviewedAt']) : null,
        createdAt: _parseDateTime(map['createdAt']),
        updatedAt: _parseDateTime(map['updatedAt']),
        isHalfDay: map['isHalfDay'] as bool? ?? false,
        totalDays: _safeDoubleExtraction(map['totalDays']),
        submittedDate: _parseDateTime(map['submittedDate']),
        reviewedDate: map['reviewedDate'] != null ? _parseDateTime(map['reviewedDate']) : null,
      );
    } catch (e) {
      print('Error creating LeaveRequest from map: $e');
      // Return a default leave request with safe values
      return LeaveRequest._createDefault(id);
    }
  }

  // Helper method to create a default leave request
  factory LeaveRequest._createDefault(String id) {
    final now = DateTime.now();
    return LeaveRequest(
      id: id.isNotEmpty ? id : 'default_${now.millisecondsSinceEpoch}',
      employeeId: 'unknown',
      employeeName: 'Unknown Employee',
      employeeEmail: 'unknown@email.com',
      department: 'Unknown Department',
      leaveType: LeaveType.other,
      startDate: now,
      endDate: now,
      reason: 'No reason provided',
      status: LeaveStatus.pending,
      requestDate: now,
      createdAt: now,
      updatedAt: now,
      isHalfDay: false,
      totalDays: 1,
      submittedDate: now,
    );
  }

  // Safe string extraction with null and empty checks
  static String _safeStringExtraction(dynamic value) {
    if (value == null) return '';
    final stringValue = value.toString().trim();
    return stringValue.isEmpty ? '' : stringValue;
  }

  // Safe nullable string extraction
  static String? _safeStringExtractionNullable(dynamic value) {
    if (value == null) return null;
    final stringValue = value.toString().trim();
    return stringValue.isEmpty ? null : stringValue;
  }

  // Safe integer extraction
  static int _safeIntExtraction(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.round();
    if (value is String) {
      final parsed = int.tryParse(value);
      return parsed ?? 0;
    }
    return 0;
  }

  // Safe double extraction
  static double _safeDoubleExtraction(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value);
      return parsed ?? 0.0;
    }
    return 0.0;
  }

  Map<String, dynamic> toMap() {
    try {
      return {
        'employeeId': employeeId,
        'employeeName': employeeName,
        'employeeEmail': employeeEmail,
        'department': department,
        'leaveType': leaveType.name,
        'startDate': Timestamp.fromDate(startDate),
        'endDate': Timestamp.fromDate(endDate),
        'reason': reason,
        'status': status.name,
        'adminComments': adminComments,
        'requestDate': Timestamp.fromDate(requestDate),
        'reviewedBy': reviewedBy,
        'reviewedAt': reviewedAt != null ? Timestamp.fromDate(reviewedAt!) : null,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
        'isHalfDay': isHalfDay,
        'totalDays': totalDays,
        'submittedDate': Timestamp.fromDate(submittedDate),
        'reviewedDate': reviewedDate != null ? Timestamp.fromDate(reviewedDate!) : null,
      };
    } catch (e) {
      print('Error converting LeaveRequest to map: $e');
      // Return a minimal map to prevent complete failure
      return {
        'employeeId': employeeId,
        'status': status.name,
        'createdAt': Timestamp.fromDate(DateTime.now()),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      };
    }
  }

  LeaveRequest copyWith({
    String? id,
    String? employeeId,
    String? employeeName,
    String? employeeEmail,
    String? department,
    LeaveType? leaveType,
    DateTime? startDate,
    DateTime? endDate,
    String? reason,
    LeaveStatus? status,
    String? adminComments,
    DateTime? requestDate,
    String? reviewedBy,
    DateTime? reviewedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isHalfDay,
    double? totalDays,
    DateTime? submittedDate,
    DateTime? reviewedDate,
  }) {
    try {
      return LeaveRequest(
        id: id ?? this.id,
        employeeId: employeeId ?? this.employeeId,
        employeeName: employeeName ?? this.employeeName,
        employeeEmail: employeeEmail ?? this.employeeEmail,
        department: department ?? this.department,
        leaveType: leaveType ?? this.leaveType,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        reason: reason ?? this.reason,
        status: status ?? this.status,
        adminComments: adminComments ?? this.adminComments,
        requestDate: requestDate ?? this.requestDate,
        reviewedBy: reviewedBy ?? this.reviewedBy,
        reviewedAt: reviewedAt ?? this.reviewedAt,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        isHalfDay: isHalfDay ?? this.isHalfDay,
        totalDays: totalDays ?? this.totalDays,
        submittedDate: submittedDate ?? this.submittedDate,
        reviewedDate: reviewedDate ?? this.reviewedDate,
      );
    } catch (e) {
      print('Error creating copy of LeaveRequest: $e');
      return this; // Return original if copy fails
    }
  }

  // Calculate duration in days with error handling
  int get durationInDays {
    try {
      if (startDate.isAfter(endDate)) return 0;
      final duration = endDate.difference(startDate).inDays + 1;
      return duration < 0 ? 0 : duration;
    } catch (e) {
      print('Error calculating duration in days: $e');
      return 0;
    }
  }

  // Calculate duration in business days (excluding weekends)
  int get durationInBusinessDays {
    try {
      if (startDate.isAfter(endDate)) return 0;

      int businessDays = 0;
      DateTime current = DateTime(startDate.year, startDate.month, startDate.day);
      final end = DateTime(endDate.year, endDate.month, endDate.day);

      while (!current.isAfter(end)) {
        // Skip weekends (Saturday = 6, Sunday = 7)
        if (current.weekday < 6) {
          businessDays++;
        }
        current = current.add(const Duration(days: 1));
      }

      return businessDays;
    } catch (e) {
      print('Error calculating business days: $e');
      return durationInDays;
    }
  }

  // Check if leave request is current/active
  bool get isActive {
    try {
      final now = DateTime.now();
      return status == LeaveStatus.approved &&
          !startDate.isAfter(now) &&
          !endDate.isBefore(now);
    } catch (e) {
      print('Error checking if leave is active: $e');
      return false;
    }
  }

  // Check if leave request is upcoming
  bool get isUpcoming {
    try {
      final now = DateTime.now();
      return status == LeaveStatus.approved && startDate.isAfter(now);
    } catch (e) {
      print('Error checking if leave is upcoming: $e');
      return false;
    }
  }

  // Check if leave request has passed
  bool get isPast {
    try {
      final now = DateTime.now();
      return endDate.isBefore(DateTime(now.year, now.month, now.day));
    } catch (e) {
      print('Error checking if leave is past: $e');
      return false;
    }
  }

  // Check if leave can be cancelled by employee
  bool get canBeCancelled {
    try {
      return status == LeaveStatus.pending ||
          (status == LeaveStatus.approved && !isPast && !isActive);
    } catch (e) {
      print('Error checking if leave can be cancelled: $e');
      return false;
    }
  }

  // Check if leave can be edited
  bool get canBeEdited {
    try {
      return status == LeaveStatus.pending && !isPast;
    } catch (e) {
      print('Error checking if leave can be edited: $e');
      return false;
    }
  }

  // Get days until leave starts
  int get daysUntilStart {
    try {
      final now = DateTime.now();
      if (startDate.isBefore(now)) return 0;
      return startDate.difference(now).inDays;
    } catch (e) {
      print('Error calculating days until start: $e');
      return 0;
    }
  }

  // Get status color for UI with error handling
  Color get statusColor {
    try {
      switch (status) {
        case LeaveStatus.pending:
          return Colors.orange;
        case LeaveStatus.approved:
          return Colors.green;
        case LeaveStatus.rejected:
          return Colors.red;
        case LeaveStatus.cancelled:
          return Colors.grey;
      }
    } catch (e) {
      print('Error getting status color: $e');
      return Colors.grey;
    }
  }

  // Get leave type color for UI with error handling
  Color get leaveTypeColor {
    try {
      switch (leaveType) {
        case LeaveType.sick:
          return Colors.red.shade300;
        case LeaveType.vacation:
          return Colors.blue.shade300;
        case LeaveType.personal:
          return Colors.purple.shade300;
        case LeaveType.emergency:
          return Colors.orange.shade300;
        case LeaveType.maternity:
        case LeaveType.paternity:
          return Colors.pink.shade300;
        case LeaveType.bereavement:
          return Colors.grey.shade400;
        case LeaveType.casual:
          return Colors.green.shade300;
        case LeaveType.annual:
          return Colors.indigo.shade300;
        case LeaveType.other:
          return Colors.grey.shade300;
      }
    } catch (e) {
      print('Error getting leave type color: $e');
      return Colors.grey.shade300;
    }
  }

  // Get status icon for UI
  IconData get statusIcon {
    try {
      switch (status) {
        case LeaveStatus.pending:
          return Icons.schedule;
        case LeaveStatus.approved:
          return Icons.check_circle;
        case LeaveStatus.rejected:
          return Icons.cancel;
        case LeaveStatus.cancelled:
          return Icons.block;
      }
    } catch (e) {
      print('Error getting status icon: $e');
      return Icons.help;
    }
  }

  // Get leave type icon for UI
  IconData get leaveTypeIcon {
    try {
      switch (leaveType) {
        case LeaveType.sick:
          return Icons.sick;
        case LeaveType.vacation:
          return Icons.beach_access;
        case LeaveType.personal:
          return Icons.person;
        case LeaveType.emergency:
          return Icons.emergency;
        case LeaveType.maternity:
        case LeaveType.paternity:
          return Icons.child_care;
        case LeaveType.bereavement:
          return Icons.sentiment_very_dissatisfied;
        case LeaveType.casual:
          return Icons.event_available;
        case LeaveType.annual:
          return Icons.calendar_today;
        case LeaveType.other:
          return Icons.more_horiz;
      }
    } catch (e) {
      print('Error getting leave type icon: $e');
      return Icons.help;
    }
  }

  // Format date range for display
  String get formattedDateRange {
    try {
      final startFormatted = '${startDate.day}/${startDate.month}/${startDate.year}';
      final endFormatted = '${endDate.day}/${endDate.month}/${endDate.year}';

      if (startDate.day == endDate.day &&
          startDate.month == endDate.month &&
          startDate.year == endDate.year) {
        return startFormatted;
      }

      return '$startFormatted - $endFormatted';
    } catch (e) {
      print('Error formatting date range: $e');
      return 'Invalid date range';
    }
  }

  // Get a summary of the leave request
  String get summary {
    try {
      return '${leaveType.displayName} from $formattedDateRange ($durationInDays ${durationInDays == 1 ? 'day' : 'days'})';
    } catch (e) {
      print('Error generating summary: $e');
      return 'Leave request';
    }
  }

  // Validate the leave request data
  bool get isValid {
    try {
      return id.isNotEmpty &&
          employeeId.isNotEmpty &&
          employeeName.isNotEmpty &&
          employeeEmail.contains('@') &&
          department.isNotEmpty &&
          reason.isNotEmpty &&
          !startDate.isAfter(endDate) &&
          durationInDays > 0;
    } catch (e) {
      print('Error validating leave request: $e');
      return false;
    }
  }

  // Parse DateTime from various formats with comprehensive error handling
  static DateTime _parseDateTime(dynamic value) {
    if (value == null) {
      print('Warning: Received null datetime value, using current time');
      return DateTime.now();
    }

    try {
      // If already a DateTime
      if (value is DateTime) return value;

      // Handle Firestore Timestamp
      if (value is Timestamp) {
        return value.toDate();
      }

      // Handle dynamic Timestamp (for older versions)
      if (value.runtimeType.toString().contains('Timestamp')) {
        try {
          return (value as dynamic).toDate();
        } catch (e) {
          print('Error parsing dynamic Timestamp: $e');
        }
      }

      // Handle string formats
      if (value is String) {
        if (value.isEmpty) {
          print('Warning: Empty datetime string, using current time');
          return DateTime.now();
        }

        try {
          return DateTime.parse(value);
        } catch (e) {
          print('Error parsing datetime string "$value": $e');
        }
      }

      // Handle milliseconds since epoch
      if (value is int) {
        try {
          return DateTime.fromMillisecondsSinceEpoch(value);
        } catch (e) {
          print('Error parsing datetime from milliseconds: $e');
        }
      }

      print('Warning: Unhandled datetime type ${value.runtimeType}, using current time');
      return DateTime.now();
    } catch (e) {
      print('Error parsing datetime: $e, using current time');
      return DateTime.now();
    }
  }

  @override
  String toString() {
    try {
      return 'LeaveRequest{\n'
          '  id: $id,\n'
          '  employeeName: $employeeName,\n'
          '  leaveType: ${leaveType.displayName},\n'
          '  status: ${status.displayName},\n'
          '  dateRange: $formattedDateRange,\n'
          '  duration: $durationInDays days,\n'
          '  isValid: $isValid\n'
          '}';
    } catch (e) {
      print('Error in toString: $e');
      return 'LeaveRequest{id: $id, error in toString}';
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    try {
      return other is LeaveRequest &&
          other.id == id &&
          other.employeeId == employeeId &&
          other.startDate == startDate &&
          other.endDate == endDate;
    } catch (e) {
      print('Error in equality comparison: $e');
      return false;
    }
  }

  @override
  int get hashCode {
    try {
      return Object.hash(id, employeeId, startDate, endDate);
    } catch (e) {
      print('Error generating hashCode: $e');
      return id.hashCode;
    }
  }

  // Convert to JSON string for debugging
  String toJsonString() {
    try {
      return toMap().toString();
    } catch (e) {
      print('Error converting to JSON string: $e');
      return '{"error": "Failed to convert to JSON"}';
    }
  }
}