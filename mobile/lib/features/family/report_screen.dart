import 'dart:convert';
import 'package:flutter/material.dart';
import '../../core/strings.dart';
import 'family_logic.dart';
import 'family_service.dart';
import 'family_ui.dart';
import 'export_document.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});
  @override State<ReportScreen> createState()=>_ReportScreenState();
}
class _ReportScreenState extends State<ReportScreen>{
  final service=FamilyService();
  final notes=TextEditingController(),questions=TextEditingController();
  bool summary=true,detail=true,includeNotes=true,includeQuestions=true;
  bool loading=true;
  String? error;
  List<Map<String,dynamic>> rows=[];
  @override void initState(){super.initState();load();}
  @override void dispose(){notes.dispose();questions.dispose();super.dispose();}
  Future<void> load()async{
    setState(()=>loading=true);
    try{final data=await service.checkins();if(mounted)setState((){rows=data;error=null;});}
    catch(_){if(mounted)setState(()=>error=tr('تعذر تحميل التسجيلات','Could not load check-ins'));}
    finally{if(mounted)setState(()=>loading=false);}
  }
  String mean(String key){
    final v=rows.map((r)=>r[key]).whereType<num>().toList();
    return v.isEmpty?'—':(v.reduce((a,b)=>a+b)/v.length).toStringAsFixed(1);
  }
  List<String> get headers=>[tr('التاريخ','Date'),tr('المزاج','Mood'),tr('الطاقة','Energy'),tr('النوم (س)','Sleep (h)'),tr('التوتر','Stress'),tr('الوحدة','Loneliness'),tr('الألم','Pain')];
  List<String> line(Map<String,dynamic> r)=>['checkin_date','mood','energy','sleep_hours','stress','loneliness','pain'].map((k)=>r[k]?.toString()??'—').toList();
  String get period=>'${dateText(day(DateTime.now()).subtract(const Duration(days:13)))} – ${dateText(DateTime.now())}';
  Future<void> makeReport()async{
    final e=const HtmlEscape().convert;
    final title=tr('تقرير المتابعة الشخصي — MamaCare','Personal follow-up report — MamaCare');
    final caution=tr('نسخة تجريبية — بيانات وهمية فقط. تقرير وصفي مبني على التسجيلات الذاتية، لا يمثل تشخيصاً ولا يُرسل تلقائياً.','Demo — fictional data only. Descriptive self-reported information, not a diagnosis. Not transmitted automatically.');
    final buffer=StringBuffer('<!doctype html><html lang="${S.isAr?'ar':'en'}" dir="${S.isAr?'rtl':'ltr'}"><head><meta charset="utf-8"><title>${e(title)}</title><style>body{font-family:Arial,Tahoma,sans-serif;color:#292431;max-width:850px;margin:32px auto;padding:20px;line-height:1.65}h1{color:#694c84;border-bottom:3px solid #c9b7dc}h2{color:#694c84}table{width:100%;border-collapse:collapse}td,th{border:1px solid #ddd;padding:8px;text-align:start}th{background:#eee4f5}p{white-space:pre-wrap;overflow-wrap:anywhere}.print{padding:12px;border:none;background:#694c84;color:white;border-radius:8px;cursor:pointer}@media print{.print{display:none}body{margin:0;max-width:none;padding:0}tr{break-inside:avoid}}</style></head><body>');
    buffer.write('<button class="print" onclick="window.print()">${e(tr("طباعة / حفظ PDF","Print / Save PDF"))}</button><h1>${e(title)}</h1><p>${e(period)}</p><p>${e(caution)}</p>');
    final plain=StringBuffer('$title\n$period\n$caution\n');
    void paragraph(String section,String value){buffer.write('<h2>${e(section)}</h2><p>${e(value)}</p>');plain.writeln('$section\n$value');}
    if(summary)paragraph(tr('ملخص آخر 14 يوماً','14-day summary'),tr('أيام مسجلة: ${rows.length}/14\nمتوسط المزاج: ${mean('mood')}/5\nمتوسط الطاقة: ${mean('energy')}/5\nمتوسط النوم: ${mean('sleep_hours')} ساعات','Days recorded: ${rows.length}/14\nMean mood: ${mean('mood')}/5\nMean energy: ${mean('energy')}/5\nMean sleep: ${mean('sleep_hours')} hours'));
    if(detail){
      buffer.write('<h2>${e(tr("التسجيلات اليومية","Daily entries"))}</h2><table><thead><tr>${headers.map((x)=>'<th>${e(x)}</th>').join()}</tr></thead><tbody>');
      plain.writeln(headers.join(' | '));
      for(final r in rows){buffer.write('<tr>${line(r).map((x)=>'<td>${e(x)}</td>').join()}</tr>');plain.writeln(line(r).join(' | '));}
      buffer.write('</tbody></table>');
    }
    if(includeNotes)paragraph(tr('ملاحظاتي والتغيرات التي لاحظتها','My notes and changes'),notes.text);
    if(includeQuestions)paragraph(tr('أسئلة للطبيبة','Questions for my clinician'),questions.text);
    buffer.write('</body></html>');
    final ok=await exportReport(buffer.toString(),plain.toString());
    if(mounted)info(context,ok?tr('في صفحة التقرير اختاري طباعة ثم Save as PDF.','In the report tab select Print, then Save as PDF.'):tr('تم نسخ التقرير النصي. تصدير PDF متاح في نسخة الويب.','Text report copied. PDF export is available in the web version.'));
  }
  @override Widget build(BuildContext context)=>FamilyPage(title:tr('تقريري للطبيبة','My clinician report'),variant:3,child:ListView(padding:const EdgeInsets.all(20),children:[
    Panel(color:const Color(0xFFE4EAF8),child:Row(children:[const Icon(Icons.picture_as_pdf_rounded,size:44,color:Color(0xFF6D5591)),const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(tr('اختاري ما تريدين مشاركته','Choose what to share'),style:const TextStyle(fontWeight:FontWeight.bold,fontSize:21)),Text(period),Text(tr('يمكنك حفظ التقرير بنفسك وإرساله إذا رغبتِ. لا إرسال تلقائي.','Save and share it yourself if you wish. Never sent automatically.'))]))])),
    if(loading)const Center(child:CircularProgressIndicator())else if(error!=null)...[Text(error!),TextButton(onPressed:load,child:Text(tr('إعادة المحاولة','Retry')))]else ...[
      heading(tr('محتوى التقرير','Report content')),
      Panel(child:Column(children:[
        CheckboxListTile(value:summary,onChanged:(v)=>setState(()=>summary=v??false),title:Text(tr('الملخص: النوم والمزاج والطاقة','Summary: sleep, mood & energy'))),
        CheckboxListTile(value:detail,onChanged:(v)=>setState(()=>detail=v??false),title:Text(tr('جدول التسجيلات اليومية','Daily entries table'))),
        CheckboxListTile(value:includeNotes,onChanged:(v)=>setState(()=>includeNotes=v??false),title:Text(tr('ملاحظات وتغيرات','Notes & changes'))),
        if(includeNotes)TextField(controller:notes,maxLength:4000,maxLines:4,decoration:InputDecoration(hintText:tr('ماذا لاحظتِ خلال الأسبوعين؟','What did you notice in the past two weeks?'))),
        CheckboxListTile(value:includeQuestions,onChanged:(v)=>setState(()=>includeQuestions=v??false),title:Text(tr('أسئلة للطبيبة','Questions for clinician'))),
        if(includeQuestions)TextField(controller:questions,maxLength:4000,maxLines:4,decoration:InputDecoration(hintText:tr('اكتبي أسئلتك هنا','Write your questions here'))),
      ])),
      if(summary)...[heading(tr('معاينة الملخص','Summary preview')),TileGrid(children:[
        Panel(color:const Color(0xFFF5DDED),child:Text(tr('المزاج\n${mean('mood')}/5','Mood\n${mean('mood')}/5'),style:const TextStyle(fontSize:19,fontWeight:FontWeight.bold))),
        Panel(color:const Color(0xFFFFEAC4),child:Text(tr('الطاقة\n${mean('energy')}/5','Energy\n${mean('energy')}/5'),style:const TextStyle(fontSize:19,fontWeight:FontWeight.bold))),
        Panel(color:const Color(0xFFE5E4F9),child:Text(tr('النوم\n${mean('sleep_hours')} س','Sleep\n${mean('sleep_hours')} h'),style:const TextStyle(fontSize:19,fontWeight:FontWeight.bold))),
      ]),Text(tr('${rows.length} من 14 يوماً مسجلاً؛ المتوسطات من القيم المتاحة فقط.','${rows.length} of 14 days recorded; averages use available values only.'))],
      const SizedBox(height:16),FilledButton.icon(onPressed:summary||detail||includeNotes||includeQuestions?makeReport:null,icon:const Icon(Icons.picture_as_pdf),label:Text(tr('إنشاء تقرير PDF','Create PDF report'))),
      Text(tr('المفكرة الخاصة غير مدرجة. الملاحظات التي تكتبينها هنا لا تُحفظ في قاعدة البيانات.','Private journal is excluded. Notes entered here are not saved in the database.')),
    ],
  ]));
}
