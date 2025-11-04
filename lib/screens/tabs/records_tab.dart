import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:heathy_app/models/health_record.dart'; // <-- 1. Import Model
import 'package:heathy_app/providers/app_provider.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../add_record_screen.dart';

class RecordsTab extends StatelessWidget {
  const RecordsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    // 2. Dữ liệu trả về giờ là List<HealthRecord>
    final List<HealthRecord> records = provider.healthRecords;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hồ sơ Sức khỏe'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => provider.fetchHealthRecords(),
          )
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : records.isEmpty
              ? const Center(child: Text('Không có hồ sơ nào.'))
              : ListView.builder(
                  itemCount: records.length,
                  itemBuilder: (context, index) {
                    // 3. 'record' giờ là một đối tượng HealthRecord
                    final record = records[index];
                    final date = record.createdAt; // (Không cần parse)

                    return Slidable(
                      endActionPane: ActionPane(
                        motion: const StretchMotion(),
                        children: [
                          SlidableAction(
                            onPressed: (_) {
                              // 4. Dùng .id thay vì ['_id']
                              provider.deleteHealthRecord(record.id);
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
                          leading: const Icon(Icons.article, color: Colors.tealAccent),
                          // 5. Dùng thuộc tính . (dấu chấm)
                          title: Text(
                              'BMI: ${record.bmi?.toStringAsFixed(1) ?? 'N/A'} (${record.bmiClassification ?? ''})'),
                          subtitle: Text(
                              '${record.weight} kg | ${record.heartRate ?? 'N/A'} bpm'),
                          trailing:
                              Text(DateFormat('dd/MM/yyyy').format(date)),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddRecordScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}