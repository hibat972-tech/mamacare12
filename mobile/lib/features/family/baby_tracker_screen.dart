import 'dart:async';
import 'package:flutter/material.dart';
import 'family_logic.dart';
import 'family_service.dart';
import 'family_ui.dart';
import 'export_document.dart';

class BabyTrackerScreen extends StatefulWidget {
  const BabyTrackerScreen({super.key,required this.birth});
  final DateTime birth;
  @override State<BabyTrackerScreen> createState()=>_BabyTrackerScreenState();
}
class _BabyTrackerScreenState extends State<BabyTrackerScreen> {
  final service=FamilyService();
  Map<String,dynamic>? profile,latestFeed,latestWeight;
  List<Map<String,dynamic>> events=[],reminders=[],received=[];
  bool loading=true,busy=false;
  String? error;
  int section=0;
  late final Timer timer;
  DateTime now=DateTime.now();
  int get age=>completedMonths(widget.birth,now);
  @override void initState(){super.initState();load();timer=Timer.periodic(const Duration(seconds:15),(_){if(mounted)setState(()=>now=DateTime.now());});}
  @override void dispose(){timer.cancel();super.dispose();}
  Future<void> load() async {
    if(!mounted)return;
    setState(()=>loading=true);
    try {
      final p=await service.profile();
      final e=await service.events();
      final r=await service.reminders();
      final v=await service.vaccineRecords();
      final f=await service.latest('feed');
      final w=await service.latest('weight');
      if(!mounted)return;
      setState((){profile=p;events=e;reminders=r;received=v;latestFeed=f;latestWeight=w;error=null;now=DateTime.now();});
    } catch (_) {if(mounted)setState(()=>error=tr('تعذر تحميل سجل الطفل. تأكدي من اتصالك وتنفيذ تحديث قاعدة البيانات.','Could not load tracker. Check connection and database migration.'));}
    finally {if(mounted)setState(()=>loading=false);}
  }
  Future<void> save(Future<void> Function() action) async {
    if(busy)return;
    setState(()=>busy=true);
    try {await action();await load();if(mounted&&error==null)info(context,tr('تم الحفظ','Saved'));}
    catch (_) {if(mounted)info(context,tr('تعذر الحفظ. راجعي البيانات والاتصال.','Could not save. Check your entries and connection.'));}
    finally {if(mounted)setState(()=>busy=false);}
  }
  List<Map<String,dynamic>> get today=>events.where((e)=>dateText(stamp(e['event_at']))==dateText(now)).toList();
  List<Map<String,dynamic>> get feeds=>today.where((e)=>e['kind']=='feed').toList();
  List<Map<String,dynamic>> get diapers=>today.where((e)=>e['kind']=='diaper').toList();
  Map<String,dynamic>? get activeSleep {
    for(final e in events) {if(e['kind']=='sleep'&&e['end_at']==null)return e;}
    return null;
  }
  num get bottleMl=>feeds.fold<num>(0,(sum,e)=>sum+((e['amount_ml'] as num?)??0));
  int get wet=>diapers.where((e)=>e['diaper_type']=='wet'||e['diaper_type']=='both').length;
  int get dirty=>diapers.where((e)=>e['diaper_type']=='dirty'||e['diaper_type']=='both').length;
  String feedName(dynamic m)=>m=='breast'?tr('رضاعة طبيعية مباشرة','Direct breastfeeding'):m=='expressed'?tr('حليب أم مسحوب','Expressed milk'):tr('حليب صناعي','Formula');
  String kindName(dynamic m)=>m=='vaccine'?tr('تطعيم','Vaccination'):m=='medicine'?tr('دواء','Medication'):m=='appointment'?tr('موعد صحي','Clinic visit'):tr('تذكير','Reminder');
  String diaperName(dynamic m)=>m=='wet'?tr('مبلل','Wet'):m=='dirty'?tr('براز','Dirty'):tr('مبلل وبراز','Both');
  void navigate(int i)=>setState(()=>section=i);
  @override Widget build(BuildContext context)=>FamilyPage(
    title:tr('رفيق طفلك','Baby tracker'),
    actions:[IconButton(tooltip:tr('تحديث','Refresh'),onPressed:busy?null:load,icon:const Icon(Icons.refresh)),IconButton(tooltip:tr('إعدادات الطفل','Baby settings'),onPressed:busy||loading||error!=null?null:editProfile,icon:const Icon(Icons.tune_rounded))],
    child:loading?const Center(child:CircularProgressIndicator()):error!=null?Center(child:Column(mainAxisSize:MainAxisSize.min,children:[Text(error!,textAlign:TextAlign.center),TextButton(onPressed:load,child:Text(tr('إعادة المحاولة','Retry')))])):ListView(padding:const EdgeInsets.all(18),children:[
      Wrap(spacing:8,runSpacing:8,children:List.generate(7,(i)=>ChoiceChip(label:Text([tr('نظرة عامة','Overview'),tr('الرضعات','Feeding'),tr('النوم','Sleep'),tr('الحفاضات','Diapers'),tr('النمو','Growth'),tr('المطاعيم','Vaccines'),tr('المواعيد والصحة','Schedule & health')][i]),selected:section==i,onSelected:(_)=>navigate(i)))),
      const SizedBox(height:16),
      if(section==0)...dashboard(),
      if(section==1)...feeding(),
      if(section==2)...sleep(),
      if(section==3)...diaperPage(),
      if(section==4)...growth(),
      if(section==5)...vaccinePage(),
      if(section==6)...healthPage(),
      const SizedBox(height:20),
      Text(tr('استخدمي بيانات وهمية فقط في هذه النسخة. الأرقام تعكس ما سجلتِه ولا تمثل تقييماً طبياً.','Fictional data only in this demo. Counts reflect recorded entries, not a medical assessment.'),style:Theme.of(context).textTheme.bodySmall),
    ]),
  );
  List<Widget> dashboard(){
    final pending=reminders.where((r)=>r['completed_at']==null).toList();
    return [
      Panel(color:const Color(0xFFE0F1EA),child:Row(children:[const Icon(Icons.child_care_rounded,size:54,color:Color(0xFF44785F)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(ageLabel(widget.birth,now),style:const TextStyle(fontWeight:FontWeight.bold,fontSize:22)),Text(tr('ملخص اليوم حسب ما سجلتِه','Today’s recorded activity'))]))])),
      if(profile==null) TextButton.icon(onPressed:editProfile,icon:const Icon(Icons.edit),label:Text(tr('أضيفي معلومات الطفل وطريقة الرضاعة','Set baby details and feeding type'))),
      heading(tr('المتابعة اليومية','Daily tracking')),
      TileGrid(children:[
        FeatureTile(icon:Icons.local_drink_rounded,title:tr('الرضعات','Feeds'),subtitle:latestFeed==null?tr('لا يوجد تسجيل','No recorded feed'):elapsed(stamp(latestFeed!['event_at']),now),color:const Color(0xFFFFE7D8),onTap:()=>navigate(1)),
        FeatureTile(icon:Icons.bedtime_rounded,title:tr('النوم','Sleep'),subtitle:activeSleep!=null?tr('نوم جارٍ · ${durationText(now.difference(stamp(activeSleep!['event_at'])))}','Sleeping · ${durationText(now.difference(stamp(activeSleep!['event_at'])))}'):durationText(sleepTotal(events,day(now),now)),color:const Color(0xFFE5E4F9),round:false,onTap:()=>navigate(2)),
        FeatureTile(icon:Icons.water_drop_rounded,title:tr('الحفاضات','Diapers'),subtitle:tr('$wet مبللة · $dirty براز','$wet wet · $dirty dirty'),color:const Color(0xFFDDEDF9),onTap:()=>navigate(3)),
        FeatureTile(icon:Icons.monitor_weight_outlined,title:tr('النمو والوزن','Growth'),subtitle:latestWeight==null?tr('أضيفي قياساً','Add a measurement'):'${latestWeight!['weight_kg']} kg',color:const Color(0xFFE5F1D9),round:false,onTap:()=>navigate(4)),
        FeatureTile(icon:Icons.vaccines_rounded,title:tr('المطاعيم','Vaccines'),subtitle:tr('مرجع الأعمار ودفتر التطعيم','Age reference & records'),color:const Color(0xFFFFEAC4),onTap:()=>navigate(5)),
        FeatureTile(icon:Icons.medication_rounded,title:tr('الصحة والمواعيد','Health & schedule'),subtitle:tr('${pending.length} مواعيد أدخلتِها','${pending.length} appointments you entered'),color:const Color(0xFFF5DDED),round:false,onTap:()=>navigate(6)),
      ]),
      heading(tr('مواعيدك وتذكيراتك','Your reminders')),
      Panel(child:pending.isEmpty?Text(tr('راجعي جدول التطعيم مع المركز وأضيفي مواعيدك بنفسك. لم تضعي أي تذكير بعد.','Review vaccination with your clinic and enter your own appointments. No reminders yet.')):Column(children:pending.take(3).map((r)=>reminderTile(r)).toList())),
      TextButton.icon(onPressed:()=>reminderDialog('appointment'),icon:const Icon(Icons.add),label:Text(tr('إضافة موعد بنفسي','Enter my own appointment'))),
    ];
  }
  Widget action(IconData icon,String label,VoidCallback f)=>FilledButton.icon(onPressed:busy?null:f,icon:Icon(icon),label:Text(label));
  List<Widget> feeding()=>[
    Panel(color:const Color(0xFFFFE7D8),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(tr('رضعات اليوم','Today’s feeds'),style:const TextStyle(fontWeight:FontWeight.bold,fontSize:20)),
      Text(tr('${feeds.length} تسجيلات · $bottleMl مل من الزجاجة','${feeds.length} logged · $bottleMl ml from bottles')),
      const SizedBox(height:10),
      Wrap(spacing:6,runSpacing:6,children:[for(final method in ['breast','expressed','formula']) Chip(label:Text('${feedName(method)}: ${feeds.where((r)=>r['feed_method']==method).length}'))]),
      if(latestFeed!=null) Text(tr('آخر تسجيل: ${elapsed(stamp(latestFeed!['event_at']),now)}','Last logged: ${elapsed(stamp(latestFeed!['event_at']),now)}')),
      const SizedBox(height:10),action(Icons.add,tr('سجلي رضعة','Log feed'),()=>eventDialog('feed')),
    ])),
    heading(tr('طريقة التغذية','Feeding details')),
    Panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(profile?['feeding']=='mixed'?tr('مختلطة','Mixed'):profile?['feeding']=='breast'?tr('طبيعية','Breastfeeding'):profile?['feeding']=='formula'?tr('صناعية','Formula'):tr('غير محددة','Not specified')),
      if((profile?['formula_name']??'').toString().isNotEmpty) Text('${profile!['formula_name']} · ${profile!['formula_type']??''}'),
      TextButton(onPressed:editProfile,child:Text(tr('تعديل النوع والاسم','Edit type & name'))),
      Text(tr('كمية الحليب الطبيعي المباشر غير مقاسة هنا. الحليب حسب إشارات الجوع والشبع، والكمية المناسبة تختلف. تابعي النمو مع الطبيبة. اتبعي تعليمات تحضير الحليب الصناعي على العبوة وإرشادات المختصة، ولا تغيّري نوعه اعتماداً على التطبيق.','Direct breastfeeding volume is not measured here. Feeding needs vary; follow hunger/fullness cues and review growth with a clinician. Follow formula preparation instructions and clinical guidance; do not change formula based on the app.')),
    ])),
    heading(tr('السجل الأخير','Recent entries')), ...eventList('feed'),
  ];
  List<Widget> sleep()=>[
    Panel(color:const Color(0xFFE5E4F9),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(tr('النوم المسجل خلال آخر 24 ساعة','Logged sleep in last 24 hours'),style:const TextStyle(fontWeight:FontWeight.bold)),
      Text(durationText(sleepTotal(events,now.subtract(const Duration(hours:24)),now)),style:const TextStyle(fontSize:32,fontWeight:FontWeight.w800)),
      if(activeSleep!=null) Text(tr('نوم جارٍ: ${durationText(now.difference(stamp(activeSleep!['event_at'])))}','Sleeping: ${durationText(now.difference(stamp(activeSleep!['event_at'])))}')),
      Wrap(spacing:10,runSpacing:10,children:[
        if(activeSleep==null) action(Icons.play_arrow_rounded,tr('بدء النوم الآن','Start sleep now'),()=>save(()=>service.addEvent({'kind':'sleep','event_at':DateTime.now().toUtc().toIso8601String()})))
        else action(Icons.stop_rounded,tr('إنهاء النوم الآن','End sleep now'),()=>save(()=>service.endSleep(activeSleep!['id'],DateTime.now()))),
        OutlinedButton.icon(onPressed:busy?null:()=>eventDialog('sleep'),icon:const Icon(Icons.edit_calendar),label:Text(tr('إدخال نوم سابق','Log past sleep'))),
      ]),
    ])),
    Panel(child:Text(tr('النوم الموصى به عموماً لهذا العمر خلال 24 ساعة (يشمل القيلولات): ${sleepReference(age)??"راجعي المختص"} ساعات. سجلّك قد يكون ناقصاً، فلا نحكم على كفاية النوم منه. ضعي الرضيع على ظهره على سطح نوم ثابت ومستوٍ وخالٍ من الأغراض.','General 24h sleep reference, including naps: ${sleepReference(age)??"ask a clinician"} hours. Logs may be incomplete, so this does not judge sleep adequacy. Place an infant on their back on a firm, flat, clear sleep surface.'))),
    heading(tr('السجل الأخير','Recent entries')),...eventList('sleep'),
  ];
  List<Widget> diaperPage()=>[
    TileGrid(maxColumns:2,children:[Panel(color:const Color(0xFFDDEDF9),child:Column(children:[const Icon(Icons.water_drop_rounded,size:32),Text('$wet',style:const TextStyle(fontSize:32)),Text(tr('مبللة اليوم','Wet today'))])),Panel(color:const Color(0xFFFFEAC4),child:Column(children:[const Icon(Icons.opacity_rounded,size:32),Text('$dirty',style:const TextStyle(fontSize:32)),Text(tr('براز اليوم','Dirty today'))]))]),
    const SizedBox(height:10),action(Icons.add,tr('سجلي تغيير حفاضة','Log diaper change'),()=>eventDialog('diaper')),
    Panel(child:Text(tr('الحفاضة التي تحوي البول والبراز تظهر في العددين. هذه الأعداد للتسجيل فقط. إذا لاحظتِ قلة الحفاضات المبللة مقارنة بالمعتاد أو تغير الرضاعة، تواصلي مع مختصة.','A diaper with both appears in both counts. These are descriptive logs. Seek clinical advice for fewer wet diapers than usual or a change in feeding.'))),
    heading(tr('السجل الأخير','Recent entries')),...eventList('diaper'),
  ];
  List<Widget> growth(){
    final referenceAge=latestWeight==null?age:completedMonths(widget.birth,stamp(latestWeight!['event_at']));
    final ref=weightReference(referenceAge,profile?['sex']??'unknown',profile?['birth_term']??'unknown');
    return [
      Panel(color:const Color(0xFFE5F1D9),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(tr('آخر وزن مسجل','Latest recorded weight'),style:const TextStyle(fontWeight:FontWeight.bold)),
        Text(latestWeight==null?'—':'${latestWeight!['weight_kg']} kg',style:const TextStyle(fontSize:32,fontWeight:FontWeight.w800)),
        if(latestWeight!=null) Text(dateText(stamp(latestWeight!['event_at']))),
        action(Icons.add,tr('إضافة وزن','Add weight'),()=>eventDialog('weight')),
      ])),
      heading(tr('مرجع النمو','Growth reference')),
      Panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        if(ref!=null)...[
          Text(tr('WHO: مرجع تقريبي للوزن حسب الجنس عند عمر $referenceAge أشهر مكتملة (وقت آخر قياس إن وُجد).','WHO: approximate weight-for-age reference at $referenceAge completed months (at last measurement, if available).')),
          const SizedBox(height:12),
          Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Text('${ref[0]} kg\n−2 SD',textAlign:TextAlign.center),Text('${ref[1]} kg\nMedian',textAlign:TextAlign.center),Text('${ref[2]} kg\n+2 SD',textAlign:TextAlign.center)]),
          const SizedBox(height:8),Container(height:9,decoration:BoxDecoration(borderRadius:BorderRadius.circular(10),gradient:const LinearGradient(colors:[Color(0xFFE4B2D1),Color(0xFF90C2AC),Color(0xFFE4B2D1)]))),
        ] else Text(tr('المرجع الشهري متاح لعمر 1–12 شهراً للأطفال المولودين بتمام الحمل عند تحديد الجنس.','Monthly reference is available at 1–12 months for term-born babies with known sex.')),
        const SizedBox(height:10),
        Text(tr('لا نحكم إن كان الوزن طبيعياً أو التغذية كافية. التقييم يحتاج العمر الدقيق والطول ومسار القياسات والفحص. راجعي طبيبة الطفل.','This does not classify weight as normal or assess feeding adequacy. Growth assessment needs exact age, length, trends and clinical examination. Check with your clinician.')),
        TextButton(onPressed:editProfile,child:Text(tr('تحديث الجنس وتمام الحمل','Update sex and gestational status'))),
      ])),
      heading(tr('مسار الوزن المسجل','Recorded weight trend')),
      if(events.where((e)=>e['kind']=='weight').length>=2) Panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[SizedBox(height:110,width:double.infinity,child:CustomPaint(painter:_WeightTrend(events.where((e)=>e['kind']=='weight').toList().reversed.toList()))),Text(tr('من الأقدم إلى الأحدث خلال 14 يوماً؛ لعرض التسجيلات وليس للتقييم الطبي.','Oldest to newest over the recorded 14-day window; visual log only, not medical assessment.'))])),
      heading(tr('قياساتك السابقة','Recent measurements')),...eventList('weight'),
    ];
  }
  List<Widget> vaccinePage(){
    final ages=vaccines.map((v)=>v.age).toSet().toList();
    return [
      Panel(color:const Color(0xFFFFEAC4),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Icon(Icons.vaccines_rounded,size:36),
        Text(tr('الجدول الفلسطيني المرجعي','Palestinian reference schedule'),style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
        Text(tr('هذا مرجع توعوي لأعمار التطعيم المبلّغ عنها، وليس موعداً فردياً. راجعي بطاقة طفلك والمركز الصحي لتأكيد اللقاحات والجرعات ومواعيدها. سجلي ما أُعطي فعلياً.','Reference ages from reported routine immunization, not individual appointments. Confirm vaccines, doses and dates with the clinic and immunization card. Record doses actually received.')),
        const SizedBox(height:10),action(Icons.event_available_rounded,tr('أضيفي موعد المركز بنفسك','Enter clinic appointment yourself'),()=>reminderDialog('vaccine')),
      ])),
      heading(tr('دفتر المطاعيم','Immunization record')),
      for(final a in ages) Card(child:ExpansionTile(title:Text(a,style:const TextStyle(fontWeight:FontWeight.w700)),subtitle:Text(tr('${vaccines.where((v)=>v.age==a&&received.any((r)=>r['dose_code']==v.code)).length}/${vaccines.where((v)=>v.age==a).length} مسجل','${vaccines.where((v)=>v.age==a&&received.any((r)=>r['dose_code']==v.code)).length}/${vaccines.where((v)=>v.age==a).length} recorded')),children:[
        for(final v in vaccines.where((v)=>v.age==a)) vaccineTile(v),
      ])),
      heading(tr('مواعيد التطعيم التي أدخلتِها','Your entered vaccine appointments')),
      if(!reminders.any((r)=>r['kind']=='vaccine')) Text(tr('لا يوجد موعد مدخل. راجعي المركز وأضيفي الموعد عند معرفته.','No entered appointment. Review with the clinic, then add it yourself.')),
      ...reminders.where((r)=>r['kind']=='vaccine').map(reminderTile),
    ];
  }
  Widget vaccineTile(VaccineDose v){
    final matches=received.where((x)=>x['dose_code']==v.code);
    final record=matches.isEmpty?null:matches.first;
    return ListTile(title:Text(v.name),subtitle:record==null?Text(tr('غير مسجل','Not recorded')):Text(record['received_date'].toString()),leading:Icon(record==null?Icons.radio_button_unchecked:Icons.check_circle,color:record==null?null:Colors.teal),onTap:busy?null:() async{
      final date=await chooseDay(context,record==null?day(now):DateTime.parse(record['received_date'].toString()));
      if(date!=null&&mounted) await save(()=>service.vaccine(v.code,date));
    },trailing:record==null?const Icon(Icons.edit_calendar):IconButton(tooltip:tr('إزالة التسجيل','Remove record'),icon:const Icon(Icons.close),onPressed:busy?null:()async{if(await confirmDelete(context)&&mounted)await save(()=>service.removeVaccine(v.code));}));
  }
  List<Widget> healthPage()=>[
    Panel(color:const Color(0xFFF5DDED),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(tr('منظمك الشخصي','Your personal schedule'),style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
      Text(tr('أدخلي موعد الدواء كما حدده المختص. لا يحدد التطبيق علاجاً أو جرعة أو تكراراً، ولا تعني رسالة تذكير وجوب إعطاء الدواء.','Enter medication times exactly as instructed by your clinician. No treatment, dose or interval is calculated; a reminder is not an instruction to administer medicine.')),
      const SizedBox(height:8),Wrap(spacing:8,runSpacing:8,children:[action(Icons.medication_rounded,tr('موعد دواء','Medication time'),()=>reminderDialog('medicine')),OutlinedButton.icon(onPressed:busy?null:()=>reminderDialog('appointment'),icon:const Icon(Icons.calendar_month),label:Text(tr('موعد صحي','Clinic appointment'))),OutlinedButton.icon(onPressed:busy?null:()=>reminderDialog('other'),icon:const Icon(Icons.notifications_outlined),label:Text(tr('تذكير آخر','Other reminder')))]),
    ])),
    heading(tr('مواعيدي','My entered reminders')),
    if(reminders.isEmpty) const Panel(child:Text('—')),
    ...reminders.map(reminderTile),
    heading(tr('الحرارة والملاحظات','Temperature & notes')),
    action(Icons.thermostat_rounded,tr('سجلي قياس حرارة','Log temperature'),()=>eventDialog('temperature')),
    Panel(color:const Color(0xFFFFF0DF),child:Text(tr('إذا كان الطفل أقل من 3 أشهر وحرارته 38°م أو أكثر، اطلبي تقييماً طبياً عاجلاً. أو إذا ظهرت صعوبة في التنفس أو خمول شديد أو تغير واضح في الرضاعة، اطلبي المساعدة الطبية فوراً. لا تنتظري تنبيهاً من التطبيق.','If a baby younger than 3 months has a measured temperature of 38°C or higher, seek urgent clinical assessment. Seek immediate medical help for breathing difficulty, severe lethargy or a significant feeding change. Do not wait for an app alert.'))),
    ...eventList('temperature'),
  ];
  Widget reminderTile(Map<String,dynamic> r){
    final at=stamp(r['scheduled_at']),done=r['completed_at']!=null;
    final delta=at.difference(now);
    return Card(child:ListTile(
      leading:Icon(done?Icons.check_circle:Icons.notifications_active_outlined,color:done?Colors.teal:const Color(0xFF785C95)),
      title:Text(r['label'].toString()),
      subtitle:Text('${kindName(r['kind'])} · ${timeText(at)}\n${done?tr('تم التسجيل: ${timeText(stamp(r['completed_at']))}','Recorded: ${timeText(stamp(r['completed_at']))}'):delta.isNegative?tr('مرّ الموعد المدخل؛ راجعي جدولك','Entered time has passed; review your schedule'):tr('بعد ${durationText(delta)}','In ${durationText(delta)}')}${(r['instructions']??'').toString().isEmpty?'':'\n${r['instructions']}'}'),
      onTap:busy?null:()=>reminderDialog(r['kind'].toString(),existing:r),
      trailing:PopupMenuButton<String>(enabled:!busy,onSelected:(s)async{
        if(s=='calendar'){
          final utc=at.toUtc().toIso8601String().replaceAll(RegExp(r'[-:]'),'').split('.').first+'Z';
          final uid='mamacare-${r['id']}-${at.millisecondsSinceEpoch}@local';
          final current=DateTime.now().toUtc().toIso8601String().replaceAll(RegExp(r'[-:]'),'').split('.').first+'Z';
          final data='BEGIN:VCALENDAR\r\nVERSION:2.0\r\nPRODID:-//MamaCare//Reminder//EN\r\nBEGIN:VEVENT\r\nUID:$uid\r\nDTSTAMP:$current\r\nDTSTART:$utc\r\nSUMMARY:MamaCare personal reminder\r\nBEGIN:VALARM\r\nTRIGGER:PT0M\r\nACTION:DISPLAY\r\nDESCRIPTION:Review your personal schedule\r\nEND:VALARM\r\nEND:VEVENT\r\nEND:VCALENDAR\r\n';
          final ok=await exportCalendar(data);if(mounted)info(context,ok?tr('استوردي ملف التقويم واختاري التنبيه.','Import calendar file and confirm the alert.'):tr('تم نسخ محتوى التقويم.','Calendar text copied.'));
        } else if(s=='done'){
          final date=await chooseMoment(context,now);
          if(date!=null&&mounted){if(date.isAfter(DateTime.now())){info(context,tr('اختاري وقتاً حدث فعلياً','Choose an actual past time'));return;}await save(()=>service.saveReminder({'completed_at':date.toUtc().toIso8601String()},id:r['id']));}
        } else if(s=='undo'){await save(()=>service.saveReminder({'completed_at':null},id:r['id']));}
        else if(s=='delete'){if(await confirmDelete(context)&&mounted)await save(()=>service.deleteReminder(r['id']));}
      },itemBuilder:(c)=>[
        if(!done)PopupMenuItem(value:'done',child:Text(tr('تسجيل ما حدث فعلياً','Record actual completion'))),
        if(done)PopupMenuItem(value:'undo',child:Text(tr('إلغاء علامة الإنجاز','Undo completion'))),
        if(!done)PopupMenuItem(value:'calendar',child:Text(tr('تصدير إلى التقويم','Export to calendar'))),
        PopupMenuItem(value:'delete',child:Text(tr('حذف التذكير','Delete reminder'))),
      ]),
    ));
  }
  List<Widget> eventList(String kind){
    final rows=events.where((r)=>r['kind']==kind).toList();
    if(rows.isEmpty)return [Panel(child:Text(tr('لا توجد تسجيلات حديثة','No recent entries')))];
    return rows.take(60).map<Widget>((r){
      final at=stamp(r['event_at']);
      final title=kind=='feed'?'${feedName(r['feed_method'])}${r['amount_ml']==null?'':' · ${r['amount_ml']} ml'}${r['duration_minutes']==null?'':' · ${r['duration_minutes']} min'}':kind=='sleep'?(r['end_at']==null?tr('نوم جارٍ','Ongoing sleep'):durationText(stamp(r['end_at']).difference(at))):kind=='diaper'?diaperName(r['diaper_type']):kind=='weight'?'${r['weight_kg']} kg':'${r['temperature_c']} °C';
      return Card(child:ListTile(title:Text(title),subtitle:Text('${timeText(at)}${(r['note']??'').toString().isEmpty?'':'\n${r['note']}'}'),trailing:IconButton(icon:const Icon(Icons.delete_outline),tooltip:tr('حذف','Delete'),onPressed:busy?null:()async{if(await confirmDelete(context)&&mounted)await save(()=>service.deleteEvent(r['id']));})));
    }).toList();
  }
  Future<void> editProfile() async{
    var sex=profile?['sex']?.toString()??'unknown',term=profile?['birth_term']?.toString()??'unknown',feeding=profile?['feeding']?.toString()??'unknown';
    final name=TextEditingController(text:profile?['formula_name']?.toString()??''),type=TextEditingController(text:profile?['formula_type']?.toString()??'');
    final result=await showDialog<Map<String,dynamic>>(context:context,builder:(c)=>StatefulBuilder(builder:(c,set)=>AlertDialog(title:Text(tr('معلومات الطفل','Baby details')),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
      dropdown(tr('الجنس','Sex'),sex,{'unknown':tr('غير محدد','Unknown'),'male':tr('ذكر','Male'),'female':tr('أنثى','Female')},(v)=>set(()=>sex=v)),
      dropdown(tr('عمر الحمل عند الولادة','Gestation at birth'),term,{'unknown':tr('غير محدد','Unknown'),'term':tr('تمام الحمل','Term'),'preterm':tr('خديج','Preterm')},(v)=>set(()=>term=v)),
      dropdown(tr('نوع التغذية','Feeding type'),feeding,{'unknown':tr('غير محدد','Unknown'),'breast':tr('طبيعية','Breast milk'),'mixed':tr('مختلطة','Mixed'),'formula':tr('صناعية','Formula')},(v)=>set(()=>feeding=v)),
      if(feeding=='formula'||feeding=='mixed')...[
        TextField(controller:name,maxLength:100,decoration:InputDecoration(labelText:tr('اسم الحليب (اختياري)','Formula name (optional)'))),
        TextField(controller:type,maxLength:100,decoration:InputDecoration(labelText:tr('النوع حسب العبوة (اختياري)','Type on label (optional)'))),
      ],
    ])),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:Text(tr('إلغاء','Cancel'))),FilledButton(onPressed:()=>Navigator.pop(c,{'sex':sex,'birth_term':term,'feeding':feeding,'formula_name':feeding=='formula'||feeding=='mixed'?name.text.trim():null,'formula_type':feeding=='formula'||feeding=='mixed'?type.text.trim():null}),child:Text(tr('حفظ','Save')))])));
    name.dispose();type.dispose();
    if(result!=null&&mounted)await save(()=>service.saveProfile(result));
  }
  Widget dropdown(String label,String value,Map<String,String> values,ValueChanged<String> change)=>DropdownButtonFormField<String>(initialValue:value,decoration:InputDecoration(labelText:label),isExpanded:true,items:values.entries.map((e)=>DropdownMenuItem(value:e.key,child:Text(e.value))).toList(),onChanged:(v){if(v!=null)change(v);});
  Future<void> eventDialog(String kind) async {
    DateTime at=DateTime.now(),end=DateTime.now();
    if(kind=='sleep')at=end.subtract(const Duration(minutes:30));
    String method=profile?['feeding']=='formula'?'formula':'breast',diaper='wet';
    final value=TextEditingController(),duration=TextEditingController(),note=TextEditingController();
    String? err;
    final result=await showDialog<Map<String,dynamic>>(context:context,builder:(c)=>StatefulBuilder(builder:(c,set)=>AlertDialog(title:Text(tr('تسجيل جديد','New record')),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
      TextButton.icon(onPressed:()async{final d=await chooseMoment(c,at);if(d!=null&&c.mounted)set(()=>at=d);},icon:const Icon(Icons.schedule),label:Text(timeText(at))),
      if(kind=='sleep')TextButton.icon(onPressed:()async{final d=await chooseMoment(c,end);if(d!=null&&c.mounted)set(()=>end=d);},icon:const Icon(Icons.stop_circle_outlined),label:Text(tr('انتهاء: ${timeText(end)}','Ended: ${timeText(end)}'))),
      if(kind=='feed')...[
        dropdown(tr('النوع','Method'),method,{'breast':feedName('breast'),'expressed':feedName('expressed'),'formula':feedName('formula')},(v)=>set(()=>method=v)),
        if(method!='breast')TextField(controller:value,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'ml')),
        if(method=='breast')TextField(controller:duration,keyboardType:TextInputType.number,decoration:InputDecoration(labelText:tr('المدة بالدقائق (اختياري)','Minutes (optional)'))),
      ],
      if(kind=='diaper')dropdown(tr('نوع الحفاضة','Diaper type'),diaper,{'wet':diaperName('wet'),'dirty':diaperName('dirty'),'both':diaperName('both')},(v)=>set(()=>diaper=v)),
      if(kind=='weight'||kind=='temperature')TextField(controller:value,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:InputDecoration(labelText:kind=='weight'?tr('الوزن kg','Weight kg'):tr('الحرارة °C','Temperature °C'))),
      TextField(controller:note,maxLength:500,maxLines:2,decoration:InputDecoration(labelText:tr('ملاحظة اختيارية','Optional note'))),
      if(err!=null)Text(err!,style:const TextStyle(color:Colors.red)),
    ])),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:Text(tr('إلغاء','Cancel'))),FilledButton(onPressed:(){
      final n=double.tryParse(value.text.trim().replaceAll(',','.')),mins=int.tryParse(duration.text.trim());
      final valid=(!at.isAfter(DateTime.now())&&!day(at).isBefore(day(widget.birth)))&&(kind!='sleep'||(end.isAfter(at)&&!end.isAfter(DateTime.now())))&&(kind!='feed'||(method=='breast'?(duration.text.trim().isEmpty||(mins!=null&&mins>0)):(n!=null&&n.isFinite&&n>0)))&&(kind!='weight'||(n!=null&&n.isFinite&&n>0&&n<=100))&&(kind!='temperature'||(n!=null&&n.isFinite&&n>=25&&n<=50));
      if(!valid){set(()=>err=tr('راجعي التاريخ والقيمة المدخلة','Check date and entered value'));return;}
      Navigator.pop(c,{'kind':kind,'event_at':at.toUtc().toIso8601String(),'note':note.text.trim(),if(kind=='sleep')'end_at':end.toUtc().toIso8601String(),if(kind=='feed')'feed_method':method,if(kind=='feed'&&method!='breast')'amount_ml':n,if(kind=='feed'&&method=='breast')'duration_minutes':mins,if(kind=='diaper')'diaper_type':diaper,if(kind=='weight')'weight_kg':n,if(kind=='temperature')'temperature_c':n});
    },child:Text(tr('حفظ','Save')))])));
    value.dispose();duration.dispose();note.dispose();
    if(result!=null&&mounted){
      await save(()=>service.addEvent(result));
      if(kind=='temperature'&&mounted&&completedMonths(widget.birth,stamp(result['event_at']))<3&&(result['temperature_c'] as num)>=38) {
        await showDialog<void>(context:context,builder:(c)=>AlertDialog(title:Text(tr('تنبيه صحي','Health notice')),content:Text(tr('حرارة 38°م أو أكثر لدى رضيع أقل من 3 أشهر تحتاج تقييماً طبياً عاجلاً. لا تعتمدي على التطبيق لاتخاذ القرار.','A measured temperature of 38°C or above in a baby younger than 3 months needs urgent clinical assessment. Do not rely on the app to decide care.')),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:Text(tr('فهمت','Understood')))]));
      }
    }
  }
  Future<void> reminderDialog(String kind,{Map<String,dynamic>? existing}) async {
    DateTime? at=existing==null?null:stamp(existing['scheduled_at']);
    final label=TextEditingController(text:existing?['label']?.toString()??''),instructions=TextEditingController(text:existing?['instructions']?.toString()??'');
    String? err;
    final result=await showDialog<Map<String,dynamic>>(context:context,builder:(c)=>StatefulBuilder(builder:(c,set)=>AlertDialog(title:Text(tr('موعد تحددينه بنفسك','You set the appointment')),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
      Text(kindName(kind)),
      if(kind=='medicine')Text(tr('أدخلي فقط الموعد الذي حدده المختص. لا تُحسب الجرعات أو مواعيد تكرارها.','Use only clinician-directed times. No dose or repeat interval is calculated.')),
      TextField(controller:label,maxLength:120,decoration:InputDecoration(labelText:tr('اسم التذكير','Reminder title'))),
      OutlinedButton.icon(onPressed:()async{final d=await chooseMoment(c,at??DateTime.now(),future:true);if(d!=null&&c.mounted)set(()=>at=d);},icon:const Icon(Icons.event),label:Text(at==null?tr('اختاري الموعد والوقت','Choose date and time'):timeText(at!))),
      TextField(controller:instructions,maxLength:500,maxLines:3,decoration:InputDecoration(labelText:tr('ملاحظاتك / تعليمات المختص','Your notes / clinician instructions'))),
      if(err!=null)Text(err!,style:const TextStyle(color:Colors.red)),
    ])),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:Text(tr('إلغاء','Cancel'))),FilledButton(onPressed:(){if(label.text.trim().isEmpty||at==null){set(()=>err=tr('أدخلي عنواناً وموعداً بنفسك','Enter a title and choose your own time'));return;}Navigator.pop(c,{'kind':kind,'label':label.text.trim(),'scheduled_at':at!.toUtc().toIso8601String(),'instructions':instructions.text.trim()});},child:Text(tr('حفظ الموعد','Save appointment')))])));
    label.dispose();instructions.dispose();
    if(result!=null&&mounted)await save(()=>service.saveReminder(result,id:existing?['id']));
  }
}

/// Descriptive chart of recorded weights only, never extrapolates a growth trajectory.
class _WeightTrend extends CustomPainter {
  _WeightTrend(this.rows);
  final List<Map<String,dynamic>> rows;
  @override void paint(Canvas canvas,Size size){
    if(rows.length<2||size.width<20||size.height<20)return;
    final values=rows.map((r)=>(r['weight_kg'] as num).toDouble()).toList();
    var lo=values.reduce((a,b)=>a<b?a:b),hi=values.reduce((a,b)=>a>b?a:b);
    if(hi==lo){lo-=.25;hi+=.25;}
    final stamps=rows.map((r)=>stamp(r['event_at']).millisecondsSinceEpoch).toList();
    final span=stamps.last-stamps.first;
    final points=List.generate(values.length,(i)=>Offset(10+(size.width-20)*(span==0?i/(values.length-1):(stamps[i]-stamps.first)/span),10+(size.height-20)*(hi-values[i])/(hi-lo)));
    final path=Path()..moveTo(points.first.dx,points.first.dy);
    for(final p in points.skip(1)){path.lineTo(p.dx,p.dy);}
    canvas.drawPath(path,Paint()..color=const Color(0xFF59866B)..strokeWidth=3..style=PaintingStyle.stroke..strokeCap=StrokeCap.round);
    final paint=Paint()..color=const Color(0xFF446D56);
    for(final p in points){canvas.drawCircle(p,4,paint);}
  }
  @override bool shouldRepaint(covariant _WeightTrend oldDelegate)=>true;
}
