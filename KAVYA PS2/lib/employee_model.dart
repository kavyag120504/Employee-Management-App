class Employee {
  final String name;
  final String id;
  final String role;
  final String mongoId;

  Employee({
    required this.mongoId,
    required this.name,
    required this.id,
    required this.role,
  });

  // Convert JSON to Employee object
  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      mongoId: json['_id'],
      name: json['name'],
      id: json['id'],
      role: json['role'],
    );
  }

  // Convert Employee object to JSON (if needed for POST later)
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'id': id,
      'role': role,
    };
  }
}
