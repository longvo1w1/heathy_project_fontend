import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:heathy_app/providers/app_provider.dart'; // Import AppProvider
import 'package:heathy_app/services/api_service.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart'; // Import Provider

class StatisticsTab extends StatefulWidget {
  const StatisticsTab({super.key});

  @override
  State<StatisticsTab> createState() => _StatisticsTabState();
}

class _StatisticsTabState extends State<StatisticsTab> {
  final ApiService _apiService = ApiService();
  bool _isLoading = false;
  String? _aiReport;
  String? _errorMessage;

  Future<void> _generateReport() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _aiReport = null;
    });

    try {
      // 1. Gọi API /api/analysis
      final response = await _apiService.getAIAnalysis();
      final String aiReport = response['report'];
      final String successMessage = response['message'];

      setState(() {
        _aiReport = aiReport;
        _isLoading = false;
      });

      // 2. Kích hoạt AppProvider tải lại kế hoạch tập luyện MỚI
      // (Để Tab "Tập luyện" được cập nhật)
      Provider.of<AppProvider>(context, listen: false).fetchMyWorkoutPlan();
      
      // 3. Hiển thị thông báo thành công
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(successMessage),
            backgroundColor: Colors.green,
          ),
        );
      }

    } catch (e) {
      setState(() {
        _errorMessage = "Lỗi khi tạo phân tích: $e";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Phân tích AI (PT)'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 1. Nếu đang tải
              if (_isLoading)
                Column(
                  children: [
                    SizedBox(
                      height: 150,
                      child: Lottie.asset('lib/assets/heartbeat.json'),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'AI PT đang phân tích hồ sơ của bạn...',
                      style: TextStyle(fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),

              // 2. Nếu chưa tải và chưa có báo cáo
              if (!_isLoading && _aiReport == null)
                Column(
                  children: [
                    const Icon(Icons.analytics_rounded,
                        size: 80, color: Colors.tealAccent),
                    const SizedBox(height: 20),
                    const Text(
                      'Nhận báo cáo phân tích thể trạng và khuyến nghị cá nhân hóa từ AI PT.',
                      style: TextStyle(fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: _generateReport,
                      child: const Text('Tạo Phân tích Ngay'),
                    ),
                    if (_errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 16.0),
                        child: Text(_errorMessage!,
                            style: const TextStyle(color: Colors.red)),
                      ),
                  ],
                ),

              // 3. Nếu đã có báo cáo
              if (_aiReport != null)
                Column(
                  children: [
                    // Hiển thị báo cáo (Markdown)
                    MarkdownBody(
                      data: _aiReport!,
                      styleSheet: MarkdownStyleSheet(
                        h1: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.tealAccent),
                        h2: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.tealAccent),
                        p: const TextStyle(fontSize: 15, height: 1.5),
                        listBullet: const TextStyle(fontSize: 15),
                      ),
                    ),
                    const SizedBox(height: 30),
                    // Nút để tạo lại báo cáo
                    ElevatedButton(
                      onPressed: _generateReport,
                      child: const Text('Tạo lại Phân tích'),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}