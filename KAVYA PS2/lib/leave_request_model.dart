class LeaveRequest {
  final String id;
  final String name;
  final String fromDate;
  final String toDate;
  final String reason;
  late final String status;

  LeaveRequest({
    required this.id,
    required this.name,
    required this.fromDate,
    required this.toDate,
    required this.reason,
    required this.status,
  });

  factory LeaveRequest.fromJson(Map<String, dynamic> json) {
    return LeaveRequest(
      id: json['_id'],
      name: json['name'],
      fromDate: json['fromDate'],
      toDate: json['toDate'],
      reason: json['reason'],
      status: json['status'] ?? 'Pending',
    );
  }
}
