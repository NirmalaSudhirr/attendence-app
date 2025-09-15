// models/attendence_model.dart
class AttendanceModel {
  final String id;
  final String userId;
  final String type; // 'leave' or 'permission'
  final String reason;
  final DateTime date;
  final String status; // 'pending', 'approved', 'rejected'

  AttendanceModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.reason,
    required this.date,
    required this.status,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      id: json['id'],
      userId: json['userId'],
      type: json['type'],
      reason: json['reason'],
      date: DateTime.parse(json['date']),
      status: json['status'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'type': type,
    'reason': reason,
    'date': date.toIso8601String(),
    'status': status,
  };
}
