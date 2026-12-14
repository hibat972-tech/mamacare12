import 'package:supabase_flutter/supabase_flutter.dart';

/// Reads and writes the signed-in mother's own profile row.
/// Row Level Security in the database allows access to her own row only.
class ProfileService {
  SupabaseClient get _db => Supabase.instance.client;

  Future<Map<String, dynamic>?> load() async {
    final uid = _db.auth.currentUser!.id;
    return await _db.from('mother_profiles').select().eq('mother_id', uid).maybeSingle();
  }

  Future<void> save(Map<String, dynamic> data) async {
    final uid = _db.auth.currentUser!.id;
    await _db.from('mother_profiles').upsert({'mother_id': uid, ...data});
  }
}
