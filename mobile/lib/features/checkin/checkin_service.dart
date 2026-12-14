import 'package:supabase_flutter/supabase_flutter.dart';

/// Reads and writes today's check-in of the signed-in mother.
/// Row Level Security allows access to her own rows only.
class CheckinService {
  SupabaseClient get _db => Supabase.instance.client;

  static String todayText() {
    final d = DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  Future<Map<String, dynamic>?> loadToday() async {
    final uid = _db.auth.currentUser!.id;
    return await _db
        .from('daily_checkins')
        .select()
        .eq('mother_id', uid)
        .eq('checkin_date', todayText())
        .maybeSingle();
  }

  /// One check-in per day: saving again on the same day updates it.
  Future<void> saveToday(Map<String, dynamic> data) async {
    final uid = _db.auth.currentUser!.id;
    await _db.from('daily_checkins').upsert({
      'mother_id': uid,
      'checkin_date': todayText(),
      ...data,
    });
  }
}
