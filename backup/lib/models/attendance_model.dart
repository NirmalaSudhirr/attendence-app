import 'package:intl/intl.dart';

class AttendanceModel {
  final String id;
  final String userId;
  final String orgId;
  final DateTime checkInTime;
  final DateTime? checkOutTime;
  final double checkInLatitude;
  final double checkInLongitude;
  final double? checkOutLatitude;
  final double? checkOutLongitude;
  final String locationId;
  String? locationName; // Location name for display purposes

  AttendanceModel({
    required this.id,
    required this.userId,
    required this.orgId,
    required this.checkInTime,
    this.checkOutTime,
    required this.checkInLatitude,
    required this.checkInLongitude,
    this.checkOutLatitude,
    this.checkOutLongitude,
    required this.locationId,
    this.locationName,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      id: json['id'],
      userId: json['userId'],
      orgId: json['orgId'],
      checkInTime: DateTime.parse(json['checkInTime']),
      checkOutTime:
          json['checkOutTime'] != null
              ? DateTime.parse(json['checkOutTime'])
              : null,
      checkInLatitude: json['checkInLatitude'],
      checkInLongitude: json['checkInLongitude'],
      checkOutLatitude: json['checkOutLatitude'],
      checkOutLongitude: json['checkOutLongitude'],
      locationId: json['locationId'],
      locationName: json['locationName'],
    );
  }

  Map<String, dynamic> toJson() {
    final DateFormat formatter = DateFormat('yyyy-MM-dd HH:mm:ss');
    return {
      'id': id,
      'userId': userId,
      'orgId': orgId,
      'checkInTime': formatter.format(checkInTime),
      'checkOutTime':
          checkOutTime != null ? formatter.format(checkOutTime!) : null,
      'checkInLatitude': checkInLatitude,
      'checkInLongitude': checkInLongitude,
      'checkOutLatitude': checkOutLatitude,
      'checkOutLongitude': checkOutLongitude,
      'locationId': locationId,
      'locationName': locationName,
    };
  }

  // Helper method to get the duration of attendance
  Duration get duration {
    if (checkOutTime == null) {
      return const Duration();
    }
    return checkOutTime!.difference(checkInTime);
  }

  // Format duration as hours and minutes
  String get formattedDuration {
    final dur = duration;
    if (dur.inSeconds == 0) {
      return "Check-in only";
    }

    final hours = dur.inHours;
    final minutes = dur.inMinutes % 60;

    return "$hours hours, $minutes minutes";
  }
}
