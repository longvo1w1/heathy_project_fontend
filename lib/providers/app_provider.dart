import 'package:flutter/material.dart';
import 'package:heathy_app/models/health_record.dart';
import 'package:heathy_app/models/reminder.dart';
import '../services/api_service.dart';

class AppProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<HealthRecord> _healthRecords = [];
  List<Reminder> _reminders = [];
  Map<String, dynamic> _myPlan = {"planDays": []}; // Lưu kế hoạch tập luyện
  
  bool _isLoading = false;

  // Getters cho các tabs
  List<HealthRecord> get healthRecords => _healthRecords;
  List<Reminder> get reminders => _reminders;
  Map<String, dynamic> get myPlan => _myPlan;
  bool get isLoading => _isLoading;

  AppProvider(String? token) {
    // Khi provider được tạo (sau khi đăng nhập), gọi API
    if (token != null) {
      fetchData();
    }
  }

  /// Tải tất cả dữ liệu cần thiết cho ứng dụng
  Future<void> fetchData() async {
    _isLoading = true;
    notifyListeners();
    // Chạy song song các API
    await Future.wait([
      fetchHealthRecords(),
      fetchReminders(),
      fetchMyWorkoutPlan(),
    ]);
    _isLoading = false;
    notifyListeners();
  }

  // --- Health Records ---
  Future<void> fetchHealthRecords() async {
    try {
      final List<dynamic> jsonList = await _apiService.getHealthRecords();
      _healthRecords = jsonList.map((json) => HealthRecord.fromJson(json)).toList();
      notifyListeners();
    } catch (e) {
      print("Lỗi tải hồ sơ: $e");
    }
  }
  
  Future<void> addHealthRecord(Map<String, dynamic> data) async {
    try {
      await _apiService.createHealthRecord(data);
      await fetchHealthRecords(); // Tải lại
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteHealthRecord(String id) async {
    try {
      await _apiService.deleteHealthRecord(id);
      _healthRecords.removeWhere((r) => r.id == id);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  // --- Reminders ---
  Future<void> fetchReminders() async {
     try {
      final List<dynamic> jsonList = await _apiService.getReminders();
      _reminders = jsonList.map((json) => Reminder.fromJson(json)).toList();
      notifyListeners();
    } catch (e) {
      print("Lỗi tải nhắc nhở: $e");
    }
  }

  Future<void> addReminder(Map<String, dynamic> data) async {
    try {
      await _apiService.createReminder(data);
      await fetchReminders();
    } catch (e) {
      rethrow;
    }
  }
  
  Future<void> updateReminder(String id, bool isActive) async {
     try {
      // Gọi API
      final updatedJson = await _apiService.updateReminder(id, {'isActive': isActive});
      // Cập nhật local
      final index = _reminders.indexWhere((r) => r.id == id);
      if (index != -1) {
        _reminders[index] = Reminder.fromJson(updatedJson);
        notifyListeners();
      }
    } catch (e) {
      print("Lỗi cập nhật nhắc nhở: $e");
    }
  }

  Future<void> deleteReminder(String id) async {
     try {
      await _apiService.deleteReminder(id);
      _reminders.removeWhere((r) => r.id == id);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  // --- Workout Plan ---
  /// Tải Kế hoạch Tập luyện cá nhân (do AI tạo)
  Future<void> fetchMyWorkoutPlan() async {
    try {
      _myPlan = await _apiService.getMyWorkoutPlan();
      notifyListeners();
    } catch (e) {
      print("Lỗi tải kế hoạch: $e");
      _myPlan = {"planDays": []}; // Đặt lại về rỗng nếu lỗi
      notifyListeners();
    }
  }
}