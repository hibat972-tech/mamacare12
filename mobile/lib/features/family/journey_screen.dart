import 'package:flutter/material.dart';
import 'family_logic.dart';
import 'family_ui.dart';

class JourneyScreen extends StatelessWidget {
  const JourneyScreen({super.key,required this.birth});
  final DateTime birth;
  @override Widget build(BuildContext context){
    final now=DateTime.now(),m=completedMonths(birth,DateTime.now());
    final stages=<int,List<String>>{
      2:['قد يبتسم استجابة لابتسامتك، ينظر لوجهك ويصدر أصواتاً غير البكاء.','May smile back, watch your face and make sounds other than crying.'],
      4:['قد يحاول جذب انتباهك بالابتسامة ويثبت رأسه عند حمله.','May smile for attention and hold the head steadier when carried.'],
      6:['قد يصل للألعاب ويضحك ويتدحرج من البطن إلى الظهر.','May reach for toys, laugh and roll from tummy to back.'],
      9:['قد يجلس دون دعم وينقل الأشياء بين يديه.','May sit without support and transfer objects between hands.'],
      12:['قد يلوّح بيده ويسحب نفسه للوقوف.','May wave and pull up to stand.'],
    };
    final previous=stages.keys.where((a)=>a<=m).toList();
    final next=stages.keys.where((a)=>a>m).toList();
    return FamilyPage(title:tr('رحلة الأم والطفل','Motherhood journey'),variant:2,child:ListView(padding:const EdgeInsets.all(20),children:[
      Panel(color:const Color(0xFFE2F0E6),child:Row(children:[const CircleAvatar(radius:36,backgroundColor:Colors.white,child:Icon(Icons.spa_rounded,size:36,color:Color(0xFF4C8069))),const SizedBox(width:16),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(ageLabel(birth,now),style:const TextStyle(fontSize:24,fontWeight:FontWeight.bold)),Text(tr('رحلتكما تبدأ من تاريخ الولادة المسجل','Your journey follows the recorded birth date'))]))])),
      heading(tr('لكِ أنتِ','For you')),
      TileGrid(maxColumns:2,children:[
        Panel(color:const Color(0xFFFBE8EE),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.favorite_rounded,size:30,color:Color(0xFFAA5679)),heading(tr('التعافي','Recovery')),Text(m<2?tr('امنحي جسمك وقتاً للتعافي، واطلبي المساعدة عندما تحتاجينها. ناقشي الألم أو الأعراض المستمرة مع الطبيبة.','Give yourself recovery time and ask for help. Discuss persistent pain or symptoms with your clinician.'):tr('راجعي احتياجاتك في هذه المرحلة، وناقشي استمرار الألم أو تسرب البول أو أي صعوبة مع المختصة.','Check in with your recovery; discuss ongoing pain, leakage or other difficulties with a clinician.'))])),
        Panel(color:const Color(0xFFEDE7F8),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.self_improvement_rounded,size:30,color:Color(0xFF7860A1)),heading(tr('الحركة وقاع الحوض','Movement & pelvic floor')),Text(tr('اسألي المختصة عن العودة التدريجية للحركة وعن تمارين قاع الحوض (كيجل) إن كانت تناسبك. لا توجد وصفة تمرين تلقائية هنا.','Ask your clinician about gradually returning to activity and whether pelvic-floor (Kegel) exercises suit you. No automatic exercise prescription.'))])),
      ]),
      heading(tr('تطور طفلك','Baby development')),
      Panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        if(previous.isNotEmpty) ...[Text(tr('أمثلة عند عمر ${previous.last} أشهر','Examples at ${previous.last} months'),style:const TextStyle(fontWeight:FontWeight.bold)),Text(tr(stages[previous.last]![0],stages[previous.last]![1])),const SizedBox(height:12)],
        if(next.isNotEmpty)...[Text(tr('أمثلة في المرحلة القادمة: ${next.first} أشهر','Next reference stage: ${next.first} months'),style:const TextStyle(fontWeight:FontWeight.bold)),Text(tr(stages[next.first]![0],stages[next.first]![1])),const SizedBox(height:12)],
        Text(tr('هذه أمثلة عامة وليست اختباراً أو تشخيصاً. إذا كان الطفل خديجاً أو لديك قلق حول التطور، راجعي المختص لتقييم العمر المناسب.','General examples, not a screening test or diagnosis. For premature babies or developmental concerns, ask a clinician about the appropriate age reference.')),
      ])),
      heading(tr('تذكير لطيف','A gentle reminder')),
      Panel(color:const Color(0xFFFFF2D9),child:Text(tr('راجعي دفتر التطعيمات والمركز الصحي للتأكد من اللقاحات والمتابعة المناسبة لهذه المرحلة. أدخلي الموعد الحقيقي بنفسك في منظم الطفل.','Review the vaccination card and check with the clinic about vaccines and follow-up for this stage. Enter the actual appointment yourself in the tracker.'))),
      const SizedBox(height:16),Text(tr('محتوى توعوي تجريبي للمراجعة المختصة؛ لا يحل محل الرعاية الصحية.','Draft educational content for clinical review; not a substitute for care.')),
    ]));
  }
}
