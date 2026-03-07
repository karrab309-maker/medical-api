import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/user_model.dart';
import '../models/patient_model.dart';
import '../models/health_indicator_model.dart';
import '../models/report_model.dart';
import '../models/message_model.dart';

class ApiService {
  static String? _token;

  static void setToken(String? token) => _token = token;
  static String? get token => _token;

  static Map<String, String> get _headers {
    final map = {'Content-Type': 'application/json', 'Accept': 'application/json'};
    if (_token != null) map['Authorization'] = 'Bearer $_token';
    return map;
  }

  static Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/login'),
      headers: _headers,
      body: jsonEncode({'username': username, 'password': password}),
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode == 200 && data['success'] == true) {
      _token = data['token'] as String?;
      return data;
    }
    throw ApiException(data['message'] as String? ?? 'Erreur de connexion', response.statusCode);
  }

  static Future<UserModel> me() async {
    final response = await http.get(Uri.parse('${ApiConfig.baseUrl}/auth/me'), headers: _headers);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200 || data['success'] != true) {
      throw ApiException(data['message'] as String? ?? 'Non authentifié', response.statusCode);
    }
    return UserModel.fromJson(data['user'] as Map<String, dynamic>);
  }

  static Future<List<PatientModel>> getPatients() async {
    final response = await http.get(Uri.parse('${ApiConfig.baseUrl}/patients'), headers: _headers);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200 || data['success'] != true) {
      throw ApiException(data['message'] as String? ?? 'Erreur', response.statusCode);
    }
    final list = data['data'] as List<dynamic>? ?? [];
    return list.map((e) => PatientModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<PatientModel> getPatient(int id) async {
    final response = await http.get(Uri.parse('${ApiConfig.baseUrl}/patients/$id'), headers: _headers);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200 || data['success'] != true) {
      throw ApiException(data['message'] as String? ?? 'Patient non trouvé', response.statusCode);
    }
    return PatientModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  static Future<void> logout() async {
    try {
      await http.post(Uri.parse('${ApiConfig.baseUrl}/auth/logout'), headers: _headers);
    } finally {
      _token = null;
    }
  }

  /// GET /api/health-indicators?patient_id=
  static Future<List<HealthIndicator>> getHealthIndicators(int patientId) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/health-indicators').replace(queryParameters: {'patient_id': '$patientId'});
    final response = await http.get(uri, headers: _headers);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200 || data['success'] != true) {
      throw ApiException(data['message'] as String? ?? 'Erreur', response.statusCode);
    }
    final list = data['data'] as List<dynamic>? ?? [];
    return list.map((e) => HealthIndicator.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// POST /api/health-indicators (saisie température / douleur par le patient)
  static Future<HealthIndicator> createHealthIndicator({
    required int patientId,
    required int painLevel,
    required double temperature,
    String dressingStatus = 'Good',
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/health-indicators'),
      headers: _headers,
      body: jsonEncode({
        'patient_id': patientId,
        'pain_level': painLevel,
        'temperature': temperature,
        'dressing_status': dressingStatus,
      }),
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 201 && response.statusCode != 200) {
      throw ApiException(data['message'] as String? ?? 'Erreur', response.statusCode);
    }
    return HealthIndicator.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// GET /api/reports?patient_id=
  static Future<List<ReportModel>> getReports(int patientId) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/reports').replace(queryParameters: {'patient_id': '$patientId'});
    final response = await http.get(uri, headers: _headers);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200 || data['success'] != true) {
      throw ApiException(data['message'] as String? ?? 'Erreur', response.statusCode);
    }
    final list = data['data'] as List<dynamic>? ?? [];
    return list.map((e) => ReportModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// GET /api/messages ou /api/messages?with_user_id=X (conversation synchronisée)
  static Future<List<MessageModel>> getMessages({int? withUserId}) async {
    final uri = withUserId != null
        ? Uri.parse('${ApiConfig.baseUrl}/messages').replace(queryParameters: {'with_user_id': '$withUserId'})
        : Uri.parse('${ApiConfig.baseUrl}/messages');
    final response = await http.get(uri, headers: _headers);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200 || data['success'] != true) {
      throw ApiException(data['message'] as String? ?? 'Erreur', response.statusCode);
    }
    final list = data['data'] as List<dynamic>? ?? [];
    return list.map((e) => MessageModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// POST /api/messages (texte et/ou pièce jointe)
  static Future<MessageModel> sendMessage(int receiverId, String content, {File? attachment}) async {
    if (attachment != null) {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.baseUrl}/messages'),
      );
      request.headers['Authorization'] = 'Bearer $_token';
      request.headers['Accept'] = 'application/json';
      request.fields['receiver_id'] = '$receiverId';
      if (content.isNotEmpty) request.fields['content'] = content;
      request.files.add(await http.MultipartFile.fromPath('attachment', attachment.path));
      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 201 && response.statusCode != 200) {
        throw ApiException(data['message'] as String? ?? 'Erreur', response.statusCode);
      }
      return MessageModel.fromJson(data['data'] as Map<String, dynamic>);
    }
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/messages'),
      headers: _headers,
      body: jsonEncode({'receiver_id': receiverId, 'content': content.isEmpty ? '[Fichier joint]' : content}),
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 201 && response.statusCode != 200) {
      throw ApiException(data['message'] as String? ?? 'Erreur', response.statusCode);
    }
    return MessageModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// POST /api/auth/profile-photo (photo de profil visible par le médecin)
  static Future<UserModel> uploadProfilePhoto(File photoFile) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${ApiConfig.baseUrl}/auth/profile-photo'),
    );
    request.headers['Authorization'] = 'Bearer $_token';
    request.headers['Accept'] = 'application/json';
    request.files.add(await http.MultipartFile.fromPath('photo', photoFile.path));
    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200 || data['success'] != true) {
      throw ApiException(data['message'] as String? ?? 'Erreur', response.statusCode);
    }
    return UserModel.fromJson(data['user'] as Map<String, dynamic>);
  }

  /// POST /api/patients/{id}/dressing-photo (multipart)
  static Future<Map<String, dynamic>> uploadDressingPhoto(
    int patientId,
    File imageFile, {
    int? painLevel,
    double? temperature,
    String? dressingStatus,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${ApiConfig.baseUrl}/patients/$patientId/dressing-photo'),
    );
    request.headers['Authorization'] = 'Bearer $_token';
    request.headers['Accept'] = 'application/json';
    request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));
    if (painLevel != null) request.fields['pain_level'] = '$painLevel';
    if (temperature != null) request.fields['temperature'] = '$temperature';
    if (dressingStatus != null) request.fields['dressing_status'] = dressingStatus;

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 201 && response.statusCode != 200) {
      throw ApiException(data['message'] as String? ?? 'Erreur', response.statusCode);
    }
    return data;
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException(this.message, this.statusCode);
  @override
  String toString() => message;
}
