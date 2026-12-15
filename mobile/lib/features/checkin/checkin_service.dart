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

  /// The most recent check-ins, newest first.
  Future<List<Map<String, dynamic>>> loadRecent({int limit = 7}) async {
    final uid = _db.auth.currentUser!.id;
    final rows = await _db
        .from('daily_checkins')
        .select('checkin_date,mood,energy,stress,loneliness,sleep_hours,pain')
        .eq('mother_id', uid)
        .order('checkin_date', ascending: false)
        .limit(limit);
    return List<Map<String, dynamic>>.from(rows);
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
