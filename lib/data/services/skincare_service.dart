import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/api_constants.dart';

class SkincareService {
  static Future<Map<String, dynamic>> getRoutines(
      String token, int page) async {
    final response = await http.get(
      Uri.parse("${ApiConstants.skincare}?page=$page&per_page=10"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Gagal memuat rutinitas");
    }
  }

  static Future<Map<String, dynamic>> getRoutine(
      String token, int routineId) async {
    final response = await http.get(
      Uri.parse("${ApiConstants.skincare}/$routineId"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Rutinitas tidak ditemukan");
    }
  }

  static Future<Map<String, dynamic>> generateRoutine(
    String token, {
    required String skinType,
    required String skinConcerns,
    required String budget,
  }) async {
    final response = await http.post(
      Uri.parse(ApiConstants.generateRoutine),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "skin_type": skinType,
        "skin_concerns": skinConcerns,
        "budget": budget,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? "Gagal generate rutinitas");
    }
  }

  static Future<void> deleteRoutine(String token, int routineId) async {
    final response = await http.delete(
      Uri.parse("${ApiConstants.skincare}/$routineId"),
      headers: {
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode != 200) {
      throw Exception("Gagal menghapus rutinitas");
    }
  }
}
