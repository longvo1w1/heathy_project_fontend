import 'package:flutter/material.dart';
import 'package:heathy_app/models/workout_model.dart';
import 'package:heathy_app/providers/app_provider.dart';
import 'package:heathy_app/screens/workout_detail_screen.dart'; // Giữ lại file này
import 'package:provider/provider.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class WorkoutsTab extends StatefulWidget {
  const WorkoutsTab({super.key});

  @override
  State<WorkoutsTab> createState() => _WorkoutsTabState();
}

class _WorkoutsTabState extends State<WorkoutsTab> {
  YoutubePlayerController? _controller;
  int? _currentlyPlayingIndex; // Dùng 1 ID duy nhất

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _onPlayVideo(int index, String videoId) {
    if (_currentlyPlayingIndex == index) {
      setState(() {
        _controller?.dispose();
        _controller = null;
        _currentlyPlayingIndex = null;
      });
      return;
    }

    _controller?.dispose();
    
    final newController = YoutubePlayerController(
      initialVideoId: videoId,
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
      ),
    );

    setState(() {
      _controller = newController;
      _currentlyPlayingIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final List<dynamic> planDays = provider.myPlan['planDays'] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kế hoạch Tập luyện (AI)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              provider.fetchMyWorkoutPlan();
            },
          )
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: provider.fetchMyWorkoutPlan,
              child: planDays.isEmpty
                  ? _buildEmptyState(context) // <-- Gọi hàm helper
                  : _buildPlanList(context, planDays), // <-- Gọi hàm helper
            ),
    );
  }

  // --- CÁC HÀM HELPER (NẰM BÊN TRONG _WorkoutsTabState) ---

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.note_add_rounded, size: 60, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'Bạn chưa có kế hoạch tập luyện.',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Hãy vào tab "Thống kê" và nhấn "Tạo Phân tích" để AI tạo kế hoạch cho bạn.',
              style: TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanList(BuildContext context, List<dynamic> planDays) {
    return ListView.builder(
      itemCount: planDays.length,
      itemBuilder: (context, dayIndex) {
        final day = planDays[dayIndex];
        final String title = day['title'] ?? 'Ngày tập';
        final List<dynamic> exercises = day['exercises'] ?? [];

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.calendar_today, color: Colors.tealAccent, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                
                if (exercises.isEmpty)
                  const Text('Không có bài tập nào cho ngày này.')
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: exercises.length,
                    separatorBuilder: (context, index) => const Divider(height: 1),
                    itemBuilder: (context, exerciseIndex) {
                      final int uniqueExerciseId = (dayIndex * 100) + exerciseIndex;
                      final exercise = exercises[exerciseIndex];
                      
                      return _buildExerciseTile(
                        context,
                        exercise,
                        uniqueExerciseId,
                      );
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildExerciseTile(BuildContext context, Map<String, dynamic> exercise, int index) {
    final String exTitle = exercise['title'] ?? 'Bài tập';
    final String exReps = exercise['reps'] ?? '';
    final String? exVideoId = exercise['youtubeVideoId'];
    
    final bool isPlaying = _currentlyPlayingIndex == index;

    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.fitness_center_rounded, color: Colors.white),
          title: Text(exTitle),
          subtitle: Text(exReps),
          trailing: (exVideoId == null)
              ? null
              : IconButton(
                  icon: Icon(
                    isPlaying ? Icons.stop_circle_rounded : Icons.play_circle_fill_rounded,
                    color: Colors.redAccent, 
                    size: 30
                  ),
                  onPressed: () {
                    // Nếu nhấn vào bài tập KHÔNG CÓ videoId
                    // (ví dụ AI tự bịa ra) thì không làm gì cả
                    if (exVideoId != null) {
                       _onPlayVideo(index, exVideoId);
                    }
                  },
                ),
        ),
        
        if (isPlaying && _controller != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: YoutubePlayer(
              controller: _controller!,
              showVideoProgressIndicator: true,
              progressIndicatorColor: Colors.tealAccent,
              
              // --- SỬA LỖI "speedometer.webp" ---
              // Tùy chỉnh thanh điều khiển (loại bỏ nút Tốc độ)
              bottomActions: [
                CurrentPosition(),
                ProgressBar(isExpanded: true),
                RemainingDuration(),
                const FullScreenButton(),
              ],
              // ----------------------------------
            ),
          ),
      ],
    );
  }
}