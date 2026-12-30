import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config.dart';
import '../../core/strings.dart';
import '../checkin/checkin_service.dart';

/// code is one of: auth, network, server
class SuggestionsException implements Exception {
  SuggestionsException(this.code);
  final String code;
}

/// Asks the FastAPI backend for today's suggestions.
/// The backend verifies the Supabase token and reads only this mother's own check-ins.
class SuggestionsService {
  Future<Map<String, dynamic>> loadToday() async {
    final token = Supabase.instance.client.auth.currentSession?.accessToken;
    if (token == null) throw SuggestionsException('auth');
    final http.Response res;
    try {
      res = await http
          .get(
            Uri.parse('${AppConfig.apiUrl}/recommendations/today').replace(queryParameters: {'lang': S.isAr ? 'ar' : 'en', 'local_day': CheckinService.todayText()}),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      throw SuggestionsException('network');
    }
    if (res.statusCode == 401) throw SuggestionsException('auth');
    if (res.statusCode != 200) throw SuggestionsException('server');
    return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
  }

  Future<List<Map<String, dynamic>>> loadLibrary() async {
    final token = Supabase.instance.client.auth.currentSession?.accessToken;
    if (token == null) throw SuggestionsException('auth');
    final res = await http.get(
      Uri.parse('${AppConfig.apiUrl}/library').replace(queryParameters: {'lang': S.isAr ? 'ar' : 'en'}),
      headers: {'Authorization': 'Bearer $token'},
    ).timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) throw SuggestionsException('server');
    final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    return List<Map<String, dynamic>>.from(data['items'] as List);
  }

  /// Sends the mother's feedback about one recommendation she was shown.
  Future<void> sendFeedback({required int historyId, int? helpful, bool? tried, bool? suitable}) async {
    final token = Supabase.instance.client.auth.currentSession?.accessToken;
    if (token == null) throw SuggestionsException('auth');
    final body = <String, dynamic>{'history_id': historyId};
    if (helpful != null) body['helpful'] = helpful;
    if (tried != null) body['tried'] = tried;
    if (suitable != null) body['suitable'] = suitable;
    final http.Response res;
    try {
      res = await http
          .post(
            Uri.parse('${AppConfig.apiUrl}/feedback'),
            headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      throw SuggestionsException('network');
    }
    if (res.statusCode == 401) throw SuggestionsException('auth');
    if (res.statusCode != 200) throw SuggestionsException('server');
  }
}
