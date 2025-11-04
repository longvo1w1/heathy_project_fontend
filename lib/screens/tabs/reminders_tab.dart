import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:heathy_app/models/reminder.dart'; // <-- 1. Import Model
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../add_reminder_screen.dart';

class RemindersTab extends StatelessWidget {
  const RemindersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    // 2. Dữ liệu trả về giờ là List<Reminder>
    final List<Reminder> reminders = provider.reminders;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nhắc nhở'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => provider.fetchReminders(),
          )
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : reminders.isEmpty
              ? const Center(child: Text('Không có nhắc nhở nào.'))
              : ListView.builder(
                  itemCount: reminders.length,
                  itemBuilder: (context, index) {
                    // 3. 'reminder' giờ là một đối tượng Reminder
                    final reminder = reminders[index];
                    final bool isActive = reminder.isActive;

                    return Slidable(
                      endActionPane: ActionPane(
                        motion: const StretchMotion(),
                        children: [
                          SlidableAction(
                            onPressed: (_) {
                              // 4. Dùng .id
                              provider.deleteReminder(reminder.id);
                            },
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            icon: Icons.delete,
                            label: 'Xóa',
                          ),
                        ],
                      ),
                      child: Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: ListTile(
                          // 5. Dùng thuộc tính . (dấu chấm)
                          leading: Icon(
                            _getIconForType(reminder.type),
                            color: isActive ? Colors.tealAccent : Colors.grey,
                          ),
                          title: Text(
                            '${_getTypeName(reminder.type)} - ${reminder.time}',
                            style: TextStyle(
                              color: isActive ? Colors.white : Colors.grey,
                              decoration: isActive
                                  ? null
                                  : TextDecoration.lineThrough,
                            ),
                          ),
                          subtitle: Text('Chu kỳ: ${reminder.cycle}'),
                          trailing: Switch(
                            value: isActive,
                            onChanged: (value) {
                              // 4. Dùng .id
                              provider.updateReminder(reminder.id, value);
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddReminderScreen()),
          );
        },
        child: const Icon(Icons.add_alarm),
      ),
    );
  }

  // (Các hàm helper này giữ nguyên, không đổi)
  IconData _getIconForType(String type) {
    switch (type) {
      case 'water':
        return Icons.water_drop;
      case 'medicine':
        return Icons.medication;
      case 'exercise':
        return Icons.fitness_center;
      default:
        return Icons.notifications;
    }
  }

  String _getTypeName(String type) {
    switch (type) {
      case 'water':
        return 'Uống nước';
      case 'medicine':
        return 'Uống thuốc';
      case 'exercise':
        return 'Tập thể dục';
      default:
        return 'Nhắc nhở';
    }
  }
}