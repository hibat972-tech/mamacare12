import 'package:supabase_flutter/supabase_flutter.dart';
import 'family_logic.dart';

class FamilyService {
  SupabaseClient get db=>Supabase.instance.client;
  String get uid=>db.auth.currentUser!.id;
  Future<Map<String,dynamic>?> profile() async => await db.from('baby_profiles').select().eq('mother_id',uid).maybeSingle();
  Future<void> saveProfile(Map<String,dynamic> data) async {await db.from('baby_profiles').upsert({'mother_id':uid,...data});}
  Future<List<Map<String,dynamic>>> events() async {
    final boundary=DateTime.now().subtract(const Duration(days:14)).toUtc().toIso8601String();
    final rows=await db.from('baby_events').select().eq('mother_id',uid)
      .or('event_at.gte.$boundary,and(kind.eq.sleep,end_at.is.null),and(kind.eq.sleep,end_at.gte.$boundary)')
      .order('event_at',ascending:false).limit(1000);
    return List<Map<String,dynamic>>.from(rows);
  }
  Future<Map<String,dynamic>?> latest(String kind) async => await db.from('baby_events').select().eq('mother_id',uid).eq('kind',kind).order('event_at',ascending:false).limit(1).maybeSingle();
  Future<void> addEvent(Map<String,dynamic> data) async {await db.from('baby_events').insert({'mother_id':uid,...data});}
  Future<void> endSleep(dynamic id,DateTime end) async {await db.from('baby_events').update({'end_at':end.toUtc().toIso8601String()}).eq('mother_id',uid).eq('id',id).isFilter('end_at',null);}
  Future<void> deleteEvent(dynamic id) async {await db.from('baby_events').delete().eq('mother_id',uid).eq('id',id);}
  Future<List<Map<String,dynamic>>> reminders() async => List<Map<String,dynamic>>.from(await db.from('baby_reminders').select().eq('mother_id',uid).order('scheduled_at').limit(500));
  Future<void> saveReminder(Map<String,dynamic> data,{dynamic id}) async {
    if(id==null) {await db.from('baby_reminders').insert({'mother_id':uid,...data});}
    else {await db.from('baby_reminders').update(data).eq('mother_id',uid).eq('id',id);}
  }
  Future<void> deleteReminder(dynamic id) async {await db.from('baby_reminders').delete().eq('mother_id',uid).eq('id',id);}
  Future<List<Map<String,dynamic>>> vaccineRecords() async => List<Map<String,dynamic>>.from(await db.from('baby_vaccine_records').select().eq('mother_id',uid));
  Future<void> vaccine(String code,DateTime date) async {await db.from('baby_vaccine_records').upsert({'mother_id':uid,'dose_code':code,'received_date':dateText(date)});}
  Future<void> removeVaccine(String code) async {await db.from('baby_vaccine_records').delete().eq('mother_id',uid).eq('dose_code',code);}
  Future<Map<String,dynamic>?> journal(DateTime date) async => await db.from('private_journal').select().eq('mother_id',uid).eq('entry_date',dateText(date)).maybeSingle();
  Future<void> saveJournal(DateTime date,Map<String,dynamic> data) async {await db.from('private_journal').upsert({'mother_id':uid,'entry_date':dateText(date),...data});}
  Future<void> deleteJournal(DateTime date) async {await db.from('private_journal').delete().eq('mother_id',uid).eq('entry_date',dateText(date));}
  Future<List<Map<String,dynamic>>> checkins() async => List<Map<String,dynamic>>.from(await db.from('daily_checkins').select('checkin_date,mood,energy,sleep_hours,stress,loneliness,pain').eq('mother_id',uid).gte('checkin_date',dateText(day(DateTime.now()).subtract(const Duration(days:13)))).lte('checkin_date',dateText(DateTime.now())).order('checkin_date',ascending:false).limit(14));
}
