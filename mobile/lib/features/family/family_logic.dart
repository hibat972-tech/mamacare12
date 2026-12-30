import '../../core/strings.dart';

String tr(String ar, String en) => S.pick([ar,en]);
DateTime day(DateTime d) => DateTime(d.year,d.month,d.day);
String dateText(DateTime d) => '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';
String timeText(DateTime d) => '${dateText(d)}  ${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}';
DateTime stamp(dynamic value) => DateTime.parse(value.toString()).toLocal();
DateTime plusMonths(DateTime birth,int months) {
  final first = DateTime(birth.year,birth.month+months,1);
  final last = DateTime(first.year,first.month+1,0).day;
  return DateTime(first.year,first.month,birth.day>last?last:birth.day);
}
int completedMonths(DateTime birth,DateTime now) {
  if (day(now).isBefore(day(birth))) return -1;
  var m=(now.year-birth.year)*12+now.month-birth.month;
  if(day(now).isBefore(plusMonths(birth,m))) m--;
  return m;
}
String ageLabel(DateTime birth,DateTime now) {
  final m=completedMonths(birth,now);
  if(m<0) return tr('راجعي تاريخ الولادة','Check birth date');
  return tr('الشهر ${m+1} · ${m} أشهر مكتملة','Month ${m+1} · ${m} completed months');
}
String durationText(Duration d) {
  if(d.isNegative) d=Duration.zero;
  return tr('${d.inHours} س ${d.inMinutes%60} د','${d.inHours}h ${d.inMinutes%60}m');
}
String elapsed(DateTime d, DateTime now) => tr('منذ ${durationText(now.difference(d))}','${durationText(now.difference(d))} ago');

/// Merge overlapping logs and clip to the chosen window.
Duration sleepTotal(List<Map<String,dynamic>> rows,DateTime start,DateTime end) {
  final spans=<List<DateTime>>[];
  for(final r in rows.where((r)=>r['kind']=='sleep')) {
    var a=stamp(r['event_at']); var b=r['end_at']==null?end:stamp(r['end_at']);
    if(a.isBefore(start)) a=start; if(b.isAfter(end)) b=end;
    if(b.isAfter(a)) spans.add([a,b]);
  }
  spans.sort((a,b)=>a.first.compareTo(b.first));
  if(spans.isEmpty) return Duration.zero;
  var a=spans.first.first,b=spans.first.last;
  var total=Duration.zero;
  for(final s in spans.skip(1)) {
    if(s.first.isAfter(b)) { total+=b.difference(a); a=s.first; b=s.last; }
    else if(s.last.isAfter(b)) { b=s.last; }
  }
  return total+b.difference(a);
}
String? sleepReference(int m) => m<0?null:m<4?'14–17':m<12?'12–16':m<36?'11–14':null;
const _boys=[[2.5,3.3,4.4],[3.4,4.5,5.8],[4.3,5.6,7.1],[5.0,6.4,8.0],[5.6,7.0,8.7],[6.0,7.5,9.3],[6.4,7.9,9.8],[6.7,8.3,10.3],[6.9,8.6,10.7],[7.1,8.9,11.0],[7.4,9.2,11.4],[7.6,9.4,11.7],[7.7,9.6,12.0]];
const _girls=[[2.4,3.2,4.2],[3.2,4.2,5.5],[3.9,5.1,6.6],[4.5,5.8,7.5],[5.0,6.4,8.2],[5.4,6.9,8.8],[5.7,7.3,9.3],[6.0,7.6,9.8],[6.3,7.9,10.2],[6.5,8.2,10.5],[6.7,8.5,10.9],[6.9,8.7,11.2],[7.0,8.9,11.5]];
List<double>? weightReference(int m,String sex,String term) {
  if(term!='term'||m<1||m>12) return null;
  return sex=='male'?_boys[m]:sex=='female'?_girls[m]:null;
}
class VaccineDose {
  const VaccineDose(this.code,this.ageAr,this.ageEn,this.ar,this.en);
  final String code,ageAr,ageEn,ar,en;
  String get age=>tr(ageAr,ageEn);
  String get name=>tr(ar,en);
}
// Reference ages only. No conversion to individual due dates or reminders.
const vaccines=[
 VaccineDose('hepB0','عند الولادة','At birth','التهاب الكبد ب','Hepatitis B'),
 VaccineDose('bcg','الأسبوع الأول','First week','السل (BCG)','BCG'),
 VaccineDose('ipv1','شهر واحد','1 month','شلل الأطفال المعطّل 1','IPV 1'),
 VaccineDose('ipv2','شهران','2 months','شلل الأطفال المعطّل 2','IPV 2'),
 VaccineDose('penta1','شهران','2 months','الخماسي 1','Pentavalent 1'),
 VaccineDose('opv1','شهران','2 months','شلل الأطفال الفموي 1','OPV 1'),
 VaccineDose('pcv1','شهران','2 months','المكورات الرئوية 1','PCV 1'),
 VaccineDose('rota1','شهران','2 months','الروتا 1','Rotavirus 1'),
 VaccineDose('penta2','4 أشهر','4 months','الخماسي 2','Pentavalent 2'),
 VaccineDose('opv2','4 أشهر','4 months','شلل الأطفال الفموي 2','OPV 2'),
 VaccineDose('pcv2','4 أشهر','4 months','المكورات الرئوية 2','PCV 2'),
 VaccineDose('rota2','4 أشهر','4 months','الروتا 2','Rotavirus 2'),
 VaccineDose('penta3','6 أشهر','6 months','الخماسي 3','Pentavalent 3'),
 VaccineDose('opv3','6 أشهر','6 months','شلل الأطفال الفموي 3','OPV 3'),
 VaccineDose('rota3','6 أشهر','6 months','الروتا 3 (بحسب المنتج والبرنامج)','Rotavirus 3 (product/program dependent)'),
 VaccineDose('pcv3','12 شهراً','12 months','المكورات الرئوية 3','PCV 3'),
 VaccineDose('mmr1','12 شهراً','12 months','الحصبة والنكاف والحصبة الألمانية 1','MMR 1'),
 VaccineDose('mmr2','18 شهراً','18 months','الحصبة والنكاف والحصبة الألمانية 2','MMR 2'),
 VaccineDose('dtp4','18 شهراً','18 months','الثلاثي المعزّز','DTP booster'),
 VaccineDose('opv4','18 شهراً','18 months','شلل الأطفال الفموي 4','OPV 4'),
 VaccineDose('dt','6 سنوات','6 years','الدفتيريا والكزاز','DT'),
 VaccineDose('opv5','6 سنوات','6 years','شلل الأطفال الفموي 5','OPV 5'),
 VaccineDose('td','15 سنة','15 years','الكزاز والدفتيريا','Td'),
];
