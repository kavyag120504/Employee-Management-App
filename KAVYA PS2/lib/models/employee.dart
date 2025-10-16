class Employee {
  final String id;
  final String uid;
  final String fullName;
  final String employeeId;
  final String email;
  final String phoneNumber;
  final String role;
  final String department;
  final String position;
  final DateTime joinDate;
  final bool isAdmin;
  final String? profileImageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  Employee({
    required this.id,
    required this.uid,
    required this.fullName,
    required this.employeeId,
    required this.email,
    required this.phoneNumber,
    required this.role,
    required this.department,
    required this.position,
    required this.joinDate,
    required this.isAdmin,
    this.profileImageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  // Your original fromMap method - keep for backward compatibility
  factory Employee.fromMap(String id, Map<String, dynamic> map) {
    return Employee(
      id: id,
      uid: map['uid'] ?? '',
      fullName: map['fullName'] ?? '',
      employeeId: map['employeeId'] ?? '',
      email: map['email'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      role: map['role'] ?? 'Employee',
      department: map['department'] ?? '',
      position: map['position'] ?? '',
      joinDate: _parseDateTime(map['joinDate']),
      isAdmin: map['isAdmin'] ?? false,
      profileImageUrl: map['profileImageUrl'],
      createdAt: _parseDateTime(map['createdAt']),
      updatedAt: _parseDateTime(map['updatedAt']),
    );
  }

  // Additional fromMap method for Firebase screens compatibility
  factory Employee.fromMapWithId(Map<String, dynamic> map, String id) {
    return Employee(
      id: id,
      uid: id, // Use the document ID as uid for Firebase
      fullName: map['fullName'] ?? '',
      employeeId: map['employeeId'] ?? '',
      email: map['email'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      role: map['role'] ?? 'Employee',
      department: map['department'] ?? '',
      position: map['position'] ?? '',
      joinDate: _parseDateTime(map['joinDate']),
      isAdmin: map['isAdmin'] ?? false,
      profileImageUrl: map['profileImageUrl'],
      createdAt: _parseDateTime(map['createdAt']),
      updatedAt: _parseDateTime(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'employeeId': employeeId,
      'email': email,
      'phoneNumber': phoneNumber,
      'role': role,
      'department': department,
      'position': position,
      'joinDate': joinDate.toIso8601String(),
      'isAdmin': isAdmin,
      'profileImageUrl': profileImageUrl,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Employee copyWith({
    String? id,
    String? uid,
    String? fullName,
    String? employeeId,
    String? email,
    String? phoneNumber,
    String? role,
    String? department,
    String? position,
    DateTime? joinDate,
    bool? isAdmin,
    String? profileImageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Employee(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      fullName: fullName ?? this.fullName,
      employeeId: employeeId ?? this.employeeId,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
      department: department ?? this.department,
      position: position ?? this.position,
      joinDate: joinDate ?? this.joinDate,
      isAdmin: isAdmin ?? this.isAdmin,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();

    if (value is DateTime) return value;

    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return DateTime.now();
      }
    }

    // Handle Firestore Timestamp
    if (value.runtimeType.toString().contains('Timestamp')) {
      try {
        return (value as dynamic).toDate();
      } catch (e) {
        return DateTime.now();
      }
    }

    return DateTime.now();
  }

  @override
  String toString() {
    return 'Employee{id: $id, fullName: $fullName, email: $email, role: $role}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Employee &&
        other.id == id &&
        other.email == email;
  }

  @override
  int get hashCode {
    return id.hashCode ^ email.hashCode;
  }
}