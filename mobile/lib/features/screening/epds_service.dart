import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config.dart';
import '../../core/strings.dart';

/// code is one of: auth, network, server, invalid
class EpdsException implements Exception {
  EpdsException(this.code);
  final String code;
}

/// Sends the EPDS answers to the FastAPI backend, which scores them and stores the result.
class EpdsService {
  Future<Map<String, dynamic>> submit(List<int> scores) async {
    final token = Supabase.instance.client.auth.currentSession?.accessToken;
    if (token == null) throw EpdsException('auth');
    final http.Response res;
    try {
      res = await http
          .post(
            Uri.parse('${AppConfig.apiUrl}/screening/epds/submit').replace(queryParameters: {'lang': S.isAr ? 'ar' : 'en'}),
            headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
            body: jsonEncode({'answers': scores}),
          )
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      throw EpdsException('network');
    }
    if (res.statusCode == 401) throw EpdsException('auth');
    if (res.statusCode == 422) throw EpdsException('invalid');
    if (res.statusCode != 200) throw EpdsException('server');
    return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
  }
}
