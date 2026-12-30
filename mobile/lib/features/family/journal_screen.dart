import 'package:flutter/material.dart';
import 'family_logic.dart';
import 'family_service.dart';
import 'family_ui.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});
  @override State<JournalScreen> createState()=>_JournalScreenState();
}
class _JournalScreenState extends State<JournalScreen>{
  final service=FamilyService();
  final fields=List.generate(4,(_)=>TextEditingController());
  final keys=['day_text','happy_text','hard_text','tomorrow_text'];
  DateTime selected=day(DateTime.now());
  bool loading=true,busy=false,dirty=false,exists=false;
  String? error;
  @override void initState(){super.initState();load();}
  @override void dispose(){for(final f in fields){f.dispose();}super.dispose();}
  Future<void> load() async {
    setState(()=>loading=true);
    try{
      final row=await service.journal(selected);
      if(!mounted)return;
      for(var i=0;i<4;i++){fields[i].text=row?[keys[i]]?.toString()??'';}
      setState((){dirty=false;exists=row!=null;error=null;});
    }catch(_){if(mounted)setState(()=>error=tr('تعذر تحميل الصفحة. تأكدي من قاعدة البيانات والاتصال.','Could not load journal. Check database and connection.'));}
    finally{if(mounted)setState(()=>loading=false);}
  }
  Future<bool> discard() async{
    if(!dirty)return true;
    return await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:Text(tr('تغييرات غير محفوظة','Unsaved changes')),content:Text(tr('هل تريدين تجاهل التعديلات؟','Discard these changes?')),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:Text(tr('البقاء','Stay'))),FilledButton(onPressed:()=>Navigator.pop(c,true),child:Text(tr('تجاهل','Discard')))]))??false;
  }
  Future<void> write({bool delete=false})async{
    if(busy)return;
    setState(()=>busy=true);
    try{
      if(delete){await service.deleteJournal(selected);}
      else{await service.saveJournal(selected,{for(var i=0;i<4;i++)keys[i]:fields[i].text});}
      await load();
      if(mounted&&error==null)info(context,tr('تم الحفظ','Saved'));
    }catch(_){if(mounted)info(context,tr('تعذر الحفظ','Could not save'));}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context){
    final titles=[tr('كيف كان يومك؟','How was your day?'),tr('ما الذي أسعدك؟','What made you happy?'),tr('ما الصعوبات التي واجهتِها؟','What was difficult?'),tr('ماذا تحتاجين غداً؟','What do you need tomorrow?')];
    final colors=[const Color(0xFFF2E6F5),const Color(0xFFFFEAC4),const Color(0xFFDDEDF9),const Color(0xFFE5F1D9)];
    final icons=[Icons.wb_sunny_outlined,Icons.favorite_border,Icons.cloud_outlined,Icons.spa_outlined];
    return PopScope(canPop:!dirty&&!busy,onPopInvokedWithResult:(didPop,result)async{
      if(!didPop&&!busy&&await discard()&&mounted){setState(()=>dirty=false);WidgetsBinding.instance.addPostFrameCallback((_){if(mounted)Navigator.of(context).pop();});}
    },child:FamilyPage(title:tr('مفكرتي الخاصة','My private journal'),variant:1,child:ListView(padding:const EdgeInsets.all(20),children:[
      Panel(color:const Color(0xFFF2E6F5),child:Row(children:[const Icon(Icons.lock_outline_rounded,size:32),const SizedBox(width:14),Expanded(child:Text(tr('مساحة خاصة بكِ. لا تُعرض في المجتمع، ولا تُضاف للتقرير أو تدريب النموذج تلقائياً.','Only your account can access these entries through the app. Not included in community, report or model training automatically.')))])),
      Row(children:[Expanded(child:heading(dateText(selected))),TextButton.icon(onPressed:busy||loading?null:()async{if(!await discard()||!mounted)return;final d=await chooseDay(context,selected);if(d!=null&&mounted){selected=d;await load();}},icon:const Icon(Icons.calendar_month),label:Text(tr('اختيار يوم','Choose day')))]),
      if(loading)const Center(child:CircularProgressIndicator()) else if(error!=null)...[Text(error!),TextButton(onPressed:load,child:Text(tr('إعادة المحاولة','Retry')))] else ...[
        TileGrid(maxColumns:2,children:List.generate(4,(i)=>Panel(color:colors[i],child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icons[i],size:28),const SizedBox(height:8),Text(titles[i],style:const TextStyle(fontWeight:FontWeight.bold)),TextField(controller:fields[i],enabled:!busy,minLines:4,maxLines:8,maxLength:4000,onChanged:(_){if(!dirty)setState(()=>dirty=true);},decoration:InputDecoration(hintText:tr('اكتبي هنا…','Write here…'),border:InputBorder.none))])))),
        const SizedBox(height:16),FilledButton.icon(onPressed:busy?null:()=>write(),icon:const Icon(Icons.lock),label:Text(tr('حفظ يومي','Save my day'))),
        if(exists)TextButton.icon(onPressed:busy?null:()async{if(await confirmDelete(context)&&mounted)await write(delete:true);},icon:const Icon(Icons.delete_outline),label:Text(tr('حذف هذه الصفحة','Delete this entry'))),
      ],
      const SizedBox(height:10),Text(tr('نسخة تجريبية: لا تدخلي بيانات أو يوميات حقيقية.','Demo: do not enter real personal journal content.')),
    ])));
  }
}
