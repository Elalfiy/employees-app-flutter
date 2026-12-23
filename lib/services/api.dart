import 'package:dio/dio.dart';

// run with: flutter run --dart-define=API_URL=http://10.0.2.2:5090 on the android emulator
class Api {
  static const baseUrl = String.fromEnvironment('API_URL', defaultValue: 'http://localhost:5090');

  static final Dio dio = Dio(BaseOptions(
    baseUrl: '$baseUrl/api',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  static void setToken(String? token) {
    if (token == null) {
      dio.options.headers.remove('Authorization');
    } else {
      dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  // the message that comes from the api, or a simple one
  static String error(Object e) {
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map && data['message'] != null) return data['message'].toString();
      if (data is Map && data['errors'] is Map) {
        final errors = (data['errors'] as Map).values.expand((v) => v as List).toList();
        if (errors.isNotEmpty) return errors.first.toString();
      }
      if (e.response == null) return "Can't reach the server, is the API running?";
    }
    return 'Something went wrong';
  }
}
