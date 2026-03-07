import 'user_model.dart';

class PatientModel {
  final int id;
  final int userId;
  final int age;
  final String gender;
  final String? medicalHistory;
  final String? doctorObservations;
  final UserModel? user;
  final List<dynamic>? operations;
  final List<dynamic>? healthIndicators;
  final List<dynamic>? alerts;
  final List<dynamic>? reports;

  PatientModel({
    required this.id,
    required this.userId,
    required this.age,
    required this.gender,
    this.medicalHistory,
    this.doctorObservations,
    this.user,
    this.operations,
    this.healthIndicators,
    this.alerts,
    this.reports,
  });

  String get displayName => user?.name ?? 'Patient #$id';
  String get subtitle => '$age ans • $gender';

  factory PatientModel.fromJson(Map<String, dynamic> json) {
    return PatientModel(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      age: json['age'] as int,
      gender: json['gender'] as String? ?? '',
      medicalHistory: json['medical_history'] as String?,
      doctorObservations: json['doctor_observations'] as String?,
      user: json['user'] != null ? UserModel.fromJson(json['user'] as Map<String, dynamic>) : null,
      operations: json['operations'] as List<dynamic>?,
      healthIndicators: (json['health_indicators'] ?? json['healthIndicators']) as List<dynamic>?,
      alerts: json['alerts'] as List<dynamic>?,
      reports: json['reports'] as List<dynamic>?,
    );
  }
}
