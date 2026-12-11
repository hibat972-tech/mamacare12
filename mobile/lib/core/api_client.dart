import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiClient {
  static const String baseUrl = 'http://localhost:8000';

  Future<Map<String, dynamic>> getRecommendationsPreview({
    required int mood,
    required int energy,
    required double sleepHours,
    int? stress,
    int? loneliness,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/recommendations/preview'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'checkins': [
          {
            'mood': mood,
            'energy': energy,
            'sleep_hours': sleepHours,
            if (stress != null) ' stress': stress,
            if (loneliness != null) 'loneliness': loneliness,
          }
        ]
      }),
    );
    if (res.statusCode == 200) {
      return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    }
    throw Exception('Server error: ${res.statusCode}');
  }
}
