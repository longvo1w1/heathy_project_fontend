import 'dart:convert';
import 'dart:typed_data'; // Để xử lý dữ liệu ảnh dạng bytes
import 'package:flutter/foundation.dart' show kIsWeb; // Để kiểm tra nền tảng
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:io'; // Vẫn cần import để hỗ trợ Mobile (nếu có)

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  XFile? _imageFile; 
  final ImagePicker _picker = ImagePicker();
  String _result = "Chưa có dữ liệu";
  bool _isLoading = false;
  final String apiUrl = "http://localhost:5000/api/food/predict"; 

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? photo = await _picker.pickImage(source: source);
      if (photo != null) {
        setState(() {
          _imageFile = photo;
          _result = "Đang phân tích...";
        });
        _uploadImage(photo);
      }
    } catch (e) {
      print("Lỗi chọn ảnh: $e");
    }
  }

  Future<void> _uploadImage(XFile image) async {
    setState(() => _isLoading = true);
    try {
      var request = http.MultipartRequest('POST', Uri.parse(apiUrl));

      if (kIsWeb) {
        Uint8List bytes = await image.readAsBytes();
        request.files.add(http.MultipartFile.fromBytes(
          'image', 
          bytes,
          filename: 'upload_from_web.jpg' // Đặt tên file giả định
        ));
      } else {
        request.files.add(await http.MultipartFile.fromPath('image', image.path));
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        var json = jsonDecode(response.body);
        if (json['success'] == true) {
           var data = json['data'];
           setState(() {
             _result = "Tổng Calo: ${data['total_calories']} Kcal\n\nDanh sách món:\n";
             List items = data['items'];
             for (var item in items) {
               _result += "- ${item['food_name']} (${item['calories']} Kcal)\n";
             }
           });
        } else {
           setState(() => _result = "Không nhận diện được món ăn nào.");
        }
      } else {
        setState(() => _result = "Lỗi Server: ${response.statusCode}");
      }
    } catch (e) {
      setState(() => _result = "Lỗi kết nối: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("AI Tính Calo (Web)")),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              
              _imageFile != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: kIsWeb 
                        ? Image.network(_imageFile!.path, height: 300, fit: BoxFit.cover) 
                        : Image.file(File(_imageFile!.path), height: 300, fit: BoxFit.cover),
                    )
                  : Container(
                      height: 200, width: 200,
                      decoration: BoxDecoration(
                        color: Colors.grey[200], 
                        borderRadius: BorderRadius.circular(15)
                      ),
                      child: const Icon(Icons.cloud_upload, size: 80, color: Colors.grey),
                    ),
              
              const SizedBox(height: 30),
              
              _isLoading
                  ? const CircularProgressIndicator()
                  : Container(
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.blue)
                      ),
                      child: Text(
                        _result,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        textAlign: TextAlign.center,
                      ),
                    ),

              const SizedBox(height: 40),

              // Nút bấm
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.add_a_photo),
                    label: const Text("Chọn ảnh món ăn"),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                      textStyle: const TextStyle(fontSize: 18),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}