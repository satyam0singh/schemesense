import 'dart:convert';
import 'package:http/http.dart' as http;
import './api_service.dart';

class ChatService {
  static Future<Map<String, dynamic>> sendChatMessage({
    required String query,
    required Map<String, dynamic> scheme,
    Map<String, dynamic>? userProfile,
  }) async {
    final url = Uri.parse("${ApiService.baseUrl}/chat");
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "query": query,
          "scheme": scheme,
          "user_profile": userProfile,
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw "Server Error: ${response.statusCode} - ${response.body}";
      }
    } catch (e) {
      throw "Network Error: Please check your internet. ($e)";
    }
  }
}
