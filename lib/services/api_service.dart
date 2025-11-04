import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class ApiService {
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<Map<String, String>> _getAuthHeaders() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // --- Auth (Chức năng 1) ---
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$kBaseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception(jsonDecode(response.body)['message']);
  }

  Future<Map<String, dynamic>> register(
      String name, String email, String password) async {
    final response = await http.post(
      Uri.parse('$kBaseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );
    if (response.statusCode == 201) return jsonDecode(response.body);
    throw Exception(jsonDecode(response.body)['message']);
  }

  // --- Health Records (Chức năng 2) ---
  Future<List<dynamic>> getHealthRecords() async {
    final response = await http.get(
      Uri.parse('$kBaseUrl/health-records/getMyHealthRecords'),
      headers: await _getAuthHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Không thể tải hồ sơ');
  }

  Future<dynamic> createHealthRecord(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$kBaseUrl/health-records/createHealthRecord'),
      headers: await _getAuthHeaders(),
      body: jsonEncode(data),
    );
    if (response.statusCode == 201) return jsonDecode(response.body);
    throw Exception('Không thể tạo hồ sơ');
  }

  Future<void> deleteHealthRecord(String id) async {
    final response = await http.delete(
      Uri.parse('$kBaseUrl/health-records/$id'),
      headers: await _getAuthHeaders(),
    );
    if (response.statusCode != 200) throw Exception('Không thể xóa hồ sơ');
  }

  // --- Reminders (Chức năng 4) ---
  Future<List<dynamic>> getReminders() async {
    final response = await http.get(
      Uri.parse('$kBaseUrl/reminders/reminders'),
      headers: await _getAuthHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Không thể tải nhắc nhở');
  }

  Future<dynamic> createReminder(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$kBaseUrl/reminders/reminders'),
      headers: await _getAuthHeaders(),
      body: jsonEncode(data),
    );
    if (response.statusCode == 201) return jsonDecode(response.body);
    throw Exception('Không thể tạo nhắc nhở');
  }

  Future<dynamic> updateReminder(String id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$kBaseUrl/reminders/$id'),
      headers: await _getAuthHeaders(),
      body: jsonEncode(data),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Không thể cập nhật nhắc nhở');
  }

  Future<void> deleteReminder(String id) async {
    final response = await http.delete(
      Uri.parse('$kBaseUrl/reminders/$id'),
      headers: await _getAuthHeaders(),
    );
    if (response.statusCode != 200) throw Exception('Không thể xóa nhắc nhở');
  }
  Future<List<dynamic>> getWorkouts() async {
    final response = await http.get(
      Uri.parse('$kBaseUrl/workouts'),
      headers: await _getAuthHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Không thể tải bài tập');
  }

  // --- Recommendations (Chức năng mới) ---
  Future<List<dynamic>> getRecommendations() async {
    final response = await http.get(
      Uri.parse('$kBaseUrl/recommendations'),
      headers: await _getAuthHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Không thể tải gợi ý');
  }
  // ... (bên trong file lib/services/api_service.dart)

  // --- Chatbot (Chức năng 6) ---
  Future<Map<String, dynamic>> sendMessageToBot(String message) async {
    final response = await http.post(
      Uri.parse('$kBaseUrl/chat/handleChatMessage'),
      headers: await _getAuthHeaders(), // Gửi kèm token
      body: jsonEncode({'message': message}),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Lỗi khi gửi tin nhắn');
  }
  Future<Map<String, dynamic>> getAIAnalysis() async {
    final response = await http.get(
      Uri.parse('$kBaseUrl/analysis'), // Gọi API mới
      headers: await _getAuthHeaders(), // Gửi kèm token
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Lỗi khi tạo phân tích');
  }
  Future<Map<String, dynamic>> getMyWorkoutPlan() async {
    final response = await http.get(
      Uri.parse('$kBaseUrl/workouts/my-plan'),
      headers: await _getAuthHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Không thể tải kế hoạch tập luyện');
  }
}