import 'package:flutter/material.dart';
import 'package:heathy_app/providers/app_provider.dart'; // Sửa 'frontend'
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class AddReminderScreen extends StatefulWidget {
  const AddReminderScreen({super.key});

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  String _selectedType = 'water';
  TimeOfDay _selectedTime = TimeOfDay.now();
  String _selectedCycle = 'daily';

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);

    final data = {
      'type': _selectedType,
      'time': _selectedTime.format(context), // (HH:mm)
      'cycle': _selectedCycle,
      'isActive': true,
    };

    try {
      await Provider.of<AppProvider>(context, listen: false).addReminder(data);
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (time != null) {
      setState(() {
        _selectedTime = time;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thêm Nhắc nhở'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // Chọn loại
            DropdownButtonFormField<String>(
              value: _selectedType,
              decoration: const InputDecoration(
                labelText: 'Loại Nhắc nhở',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'water', child: Text('Uống nước')),
                DropdownMenuItem(value: 'medicine', child: Text('Uống thuốc')),
                DropdownMenuItem(value: 'exercise', child: Text('Tập thể dục')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedType = value);
                }
              },
            ),
            const SizedBox(height: 16),
            // Chọn giờ
            ListTile(
              title: const Text('Giờ nhắc'),
              subtitle: Text(_selectedTime.format(context)),
              trailing: const Icon(Icons.arrow_drop_down),
              onTap: _pickTime,
            ),
            const SizedBox(height: 16),
            // Chọn chu kỳ
             DropdownButtonFormField<String>(
              value: _selectedCycle,
              decoration: const InputDecoration(
                labelText: 'Chu kỳ',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'daily', child: Text('Hàng ngày')),
                DropdownMenuItem(value: 'weekly', child: Text('Hàng tuần')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedCycle = value);
                }
              },
            ),
            const SizedBox(height: 20),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _submitForm,
                    child: const Text('Lưu Nhắc nhở'),
                  ),
          ],
        ),
      ),
    );
  }
}