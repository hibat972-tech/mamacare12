import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config.dart';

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
            Uri.parse('${AppConfig.apiUrl}/recommendations/today'),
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

  /// Sends the mother's feedback about one recommendation she was shown.
  Future<void> sendFeedback({required int historyId, int? helpful, bool? tried}) async {
    final token = Supabase.instance.client.auth.currentSession?.accessToken;
    if (token == null) throw SuggestionsException('auth');
    final body = <String, dynamic>{'history_id': historyId};
    if (helpful != null) body['helpful'] = helpful;
    if (tried != null) body['tried'] = tried;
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
