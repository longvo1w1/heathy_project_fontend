import 'package:flutter/material.dart';
import 'package:heathy_app/screens/tabs/chatbot_tab.dart'; // <-- 1. IMPORT TAB MỚI
import 'package:heathy_app/screens/tabs/dashboard_tab.dart';
import 'package:heathy_app/screens/tabs/records_tab.dart';
import 'package:heathy_app/screens/tabs/reminders_tab.dart';
import 'package:heathy_app/screens/tabs/statistics_tab.dart';
import 'package:heathy_app/screens/tabs/workouts_tab.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // <-- 2. THÊM TAB MỚI VÀO DANH SÁCH
  final List<Widget> _tabs = [
    const DashboardTab(),
    const RecordsTab(),
    const RemindersTab(),
    const StatisticsTab(),
    const WorkoutsTab(),
    const ChatbotTab(), // Tab AI Coach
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
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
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
          // <-- 3. THÊM NÚT TAB MỚI
          BottomNavigationBarItem(
            icon: Icon(Icons.smart_toy_rounded),
            label: 'AI Coach',
          ),
        ],
      ),
    );
  }
}