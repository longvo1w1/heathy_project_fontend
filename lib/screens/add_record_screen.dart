import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:heathy_app/providers/app_provider.dart'; // Sửa 'frontend'
import 'package:provider/provider.dart';

class AddRecordScreen extends StatefulWidget {
  const AddRecordScreen({super.key});

  @override
  State<AddRecordScreen> createState() => _AddRecordScreenState();
}

class _AddRecordScreenState extends State<AddRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final _weightController = TextEditingController();
  final _heightController = TextEditingController(); // Nhập bằng mét
  final _heartRateController = TextEditingController();
  final _systolicController = TextEditingController(); // Huyết áp
  final _diastolicController = TextEditingController();
  final _bloodSugarController = TextEditingController();

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);

    final data = {
      'weight': double.tryParse(_weightController.text) ?? 0,
      'height': double.tryParse(_heightController.text) ?? 0,
      'heartRate': int.tryParse(_heartRateController.text),
      'bloodSugar': int.tryParse(_bloodSugarController.text),
      'bloodPressure': {
        'systolic': int.tryParse(_systolicController.text),
        'diastolic': int.tryParse(_diastolicController.text),
      }
    };

    try {
      await Provider.of<AppProvider>(context, listen: false).addHealthRecord(data);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã thêm bản ghi thành công!')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thêm Bản ghi Sức khỏe'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildTextField(
              _weightController, 'Cân nặng (kg)', Icons.monitor_weight_outlined),
            _buildTextField(
              _heightController, 'Chiều cao (m)', Icons.height, hint: 'Ví dụ: 1.75'),
            _buildTextField(
              _heartRateController, 'Nhịp tim (bpm)', Icons.favorite_border, isOptional: true),
            _buildTextField(
              _bloodSugarController, 'Đường huyết (mg/dL)', Icons.bloodtype_outlined, isOptional: true),
            _buildTextField(
              _systolicController, 'Huyết áp tâm thu (Systolic)', Icons.compress, isOptional: true),
            _buildTextField(
              _diastolicController, 'Huyết áp tâm trương (Diastolic)', Icons.compress_outlined, isOptional: true),
            const SizedBox(height: 20),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _submitForm,
                    child: const Text('Lưu bản ghi'),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool isOptional = false,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: '$label ${isOptional ? "(Không bắt buộc)" : ""}',
          hintText: hint,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*')),
        ],
        validator: (value) {
          if (!isOptional && (value == null || value.isEmpty)) {
            return 'Vui lòng nhập $label';
          }
          return null;
        },
      ),
    );
  }
}