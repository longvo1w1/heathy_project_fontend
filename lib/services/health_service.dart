// import 'package:health/health.dart';

// class HealthService {

//   final Health _health = Health(useHealthConnect: true);
//   // --------------------------

//   Future<int?> fetchLastHeartRate() async {
//     // Định nghĩa các loại dữ liệu.
//     // Lưu ý: Dùng HealthDataType.HEART_RATE thay vì HealthDataType.HEART_RATE
//     final types = [HealthDataType.HEART_RATE];
    
//     // Yêu cầu quyền
//     // (Cú pháp requestAuthorization cũng thay đổi)
//     bool requested = await _health.requestAuthorization(types);

//     if (requested) {
//       DateTime endDate = DateTime.now();
//       DateTime startDate = endDate.subtract(const Duration(days: 1));

//       try {
//         // Cú pháp getHealthDataFromTypes vẫn giữ nguyên
//         List<HealthDataPoint> healthData =
//             await _health.getHealthDataFromTypes(startDate, endDate, types);
        
//         // Sắp xếp để lấy dữ liệu mới nhất
//         healthData.sort((a, b) => b.dateFrom.compareTo(a.dateFrom));

//         if (healthData.isNotEmpty) {
//           // Lấy giá trị. 'value' bây CHƯA phải là số,
//           // chúng ta cần ép kiểu nó về 'NumericHealthValue'.
//           final value = healthData.first.value;
//           if (value is NumericHealthValue) {
//              return value.numericValue.toInt();
//           }
//           return null;
//         }
//       } catch (e) {
//         print("Lỗi đọc HealthKit/GoogleFit: $e");
//         return null;
//       }
//     }
//     return null;
//   }
// }