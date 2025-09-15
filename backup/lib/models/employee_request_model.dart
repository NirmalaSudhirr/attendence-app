// models/employee_request_model.dart
class EmployeeRequestModel {
  final String requestId;
  final String employeeName;
  final String type; // 'leave' or 'permission'
  final String reason;
  final DateTime date;
  final String status; // 'pending', 'approved', 'rejected'

  EmployeeRequestModel({
    required this.requestId,
    required this.employeeName,
    required this.type,
    required this.reason,
    required this.date,
    required this.status,
  });

  factory EmployeeRequestModel.fromJson(Map<String, dynamic> json) {
    return EmployeeRequestModel(
      requestId: json['requestId'],
      employeeName: json['employeeName'],
      type: json['type'],
      reason: json['reason'],
      date: DateTime.parse(json['date']),
      status: json['status'],
    );
  }

  Map<String, dynamic> toJson() => {
    'requestId': requestId,
    'employeeName': employeeName,
    'type': type,
    'reason': reason,
    'date': date.toIso8601String(),
    'status': status,
  };
}
