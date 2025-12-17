import 'package:flutter/material.dart';
import 'package:heathy_app/screens/tabs/chatbot_tab.dart';
import 'package:heathy_app/screens/tabs/dashboard_tab.dart';
import 'package:heathy_app/screens/tabs/records_tab.dart';
import 'package:heathy_app/screens/tabs/reminders_tab.dart';
import 'package:heathy_app/screens/tabs/statistics_tab.dart';
import 'package:heathy_app/screens/tabs/workouts_tab.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

// --- 1. IMPORT MÀN HÌNH CAMERA MỚI TẠO ---
import 'package:heathy_app/screens/camera_screen.dart'; 

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _tabs = [
    const DashboardTab(),
    const RecordsTab(),
    const RemindersTab(),
    const StatisticsTab(),
    const WorkoutsTab(),
    const ChatbotTab(),
  ];

  @override
  void initState() {
    super.initState();
    Provider.of<AppProvider>(context, listen: false).fetchData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _tabs,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.teal, 
        elevation: 4.0, 
        shape: const CircleBorder(), 
        child: const Icon(Icons.camera_alt, color: Colors.white),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CameraScreen()),
          );
        },
      ),
      // Vị trí nút: Nằm treo ở giữa thanh menu dưới
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked, 

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.teal, // Màu khi được chọn
        unselectedItemColor: Colors.grey, // Màu khi chưa chọn
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_rounded),
            label: 'Tổng quan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.article_rounded),
            label: 'Hồ sơ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.alarm_rounded),
            label: 'Nhắc nhở',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_rounded),
            label: 'Thống kê',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center_rounded),
            label: 'Tập luyện',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.smart_toy_rounded),
            label: 'AI Coach',
          ),
        ],
      ),
    );
  }
}