import 'package:flutter_test/flutter_test.dart';
import 'package:rafiqa/features/family/family_logic.dart';

void main(){
  test('calendar month age counts completed months, not 30 day blocks',(){
    expect(completedMonths(DateTime(2026,1,31),DateTime(2026,2,27)),0);
    expect(completedMonths(DateTime(2026,1,31),DateTime(2026,2,28)),1);
    expect(completedMonths(DateTime(2026,1,31),DateTime(2026,3,31)),2);
    expect(completedMonths(DateTime(2026,2,1),DateTime(2026,1,31)),-1);
  });
  test('sleep merges overlaps and clips ongoing sleep',(){
    final start=DateTime(2026,1,1),end=DateTime(2026,1,1,7);
    Map<String,dynamic> row(DateTime a,DateTime? b)=>{'kind':'sleep','event_at':a.toIso8601String(),'end_at':b?.toIso8601String()};
    expect(sleepTotal([
      row(start.subtract(const Duration(hours:1)),start.add(const Duration(hours:2))),
      row(start.add(const Duration(hours:1)),start.add(const Duration(hours:3))),
      row(start.add(const Duration(hours:6)),null)
    ],start,end),const Duration(hours:4));
  });
  test('WHO reference only for known sex, term born and month 1–12',(){
    expect(weightReference(3,'female','term'),[4.5,5.8,7.5]);
    expect(weightReference(3,'male','term'),[5.0,6.4,8.0]);
    expect(weightReference(3,'female','preterm'),isNull);
    expect(weightReference(3,'unknown','term'),isNull);
    expect(weightReference(0,'female','term'),isNull);
    expect(weightReference(13,'female','term'),isNull);
  });
  test('reference age bands and vaccine codes',(){
    expect(sleepReference(3),'14–17');
    expect(sleepReference(4),'12–16');
    expect(sleepReference(12),'11–14');
    expect(sleepReference(36),isNull);
    expect(vaccines.map((v)=>v.code).toSet().length,vaccines.length);
    expect(vaccines.length,23);
  });
}
