import 'package:flutter/material.dart';
import 'package:heathy_app/providers/auth_provider.dart'; // Sửa 'frontend'
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import '../../services/health_service.dart';

class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key});

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  // final HealthService _healthService = HealthService();
  int? _nativeHeartRate;

  @override
  void initState() {
    super.initState();
    _fetchNativeHealthData();
  }

  void _fetchNativeHealthData() async {
    // final bpm = await _healthService.fetchLastHeartRate();
    if (mounted) {
      setState(() {
        _nativeHeartRate = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final userName = Provider.of<AuthProvider>(context).userName;

    return Scaffold(
      appBar: AppBar(
        title: Text('Chào, $userName!'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).logout();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          SizedBox(
            height: 200,
            child: Lottie.asset('lib/assets/heartbeat.json'),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 4.0,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const Icon(Icons.monitor_heart_rounded,
                      color: Colors.redAccent, size: 40),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Nhịp tim (từ Đồng hồ)',
                          style: Theme.of(context).textTheme.titleMedium),
                      Text(
                        _nativeHeartRate != null
                            ? '$_nativeHeartRate BPM'
                            : 'Đang đọc...',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(color: Colors.redAccent),
                      ),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: _fetchNativeHealthData,
                  ),
                ],
              ),
            ),
          ),
          // (Thêm các thẻ Dashboard khác ở đây)
        ],
      ),
    );
  }
}