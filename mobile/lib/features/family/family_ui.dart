import 'package:flutter/material.dart';
import '../../core/page_background.dart';
import 'family_logic.dart';

class FamilyPage extends StatelessWidget {
  const FamilyPage({super.key,required this.title,required this.child,this.actions=const [],this.variant=6});
  final String title;
  final Widget child;
  final List<Widget> actions;
  final int variant;
  @override Widget build(BuildContext context)=>Scaffold(
    extendBodyBehindAppBar:true,
    appBar:AppBar(title:Text(title),actions:actions),
    body:PageBackground(variant:variant,child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:1000),child:child))),
  );
}
class Panel extends StatelessWidget {
  const Panel({super.key,required this.child,this.color=Colors.white});
  final Widget child; final Color color;
  @override Widget build(BuildContext context)=>Container(
    padding:const EdgeInsets.all(16),
    decoration:BoxDecoration(color:color,borderRadius:BorderRadius.circular(22),boxShadow:const [BoxShadow(color:Color(0x08000000),blurRadius:12,offset:Offset(0,4))]),
    child:child);
}
class FeatureTile extends StatelessWidget {
  const FeatureTile({super.key,required this.icon,required this.title,required this.subtitle,required this.color,required this.onTap,this.round=true});
  final IconData icon; final String title,subtitle; final Color color; final VoidCallback onTap; final bool round;
  @override Widget build(BuildContext context)=>Material(
    color:color,borderRadius:BorderRadius.circular(24),
    child:InkWell(borderRadius:BorderRadius.circular(24),onTap:onTap,child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Container(width:44,height:44,decoration:BoxDecoration(color:Colors.white.withValues(alpha:.76),borderRadius:BorderRadius.circular(round?24:13)),child:Icon(icon,size:25,color:const Color(0xFF55416B))),const Spacer(),const Icon(Icons.arrow_outward_rounded,size:18,color:Color(0xFF55416B))]),
      const SizedBox(height:12),Text(title,style:const TextStyle(fontSize:17,fontWeight:FontWeight.w700)),const SizedBox(height:5),Text(subtitle,style:const TextStyle(fontSize:13,height:1.4)),
    ]))));
}
class TileGrid extends StatelessWidget {
  const TileGrid({super.key,required this.children,this.maxColumns=3});
  final List<Widget> children;final int maxColumns;
  @override Widget build(BuildContext context)=>LayoutBuilder(builder:(c,b){
    final cols=b.maxWidth>=780?maxColumns:b.maxWidth>=290?2:1;
    return Wrap(spacing:12,runSpacing:12,children:children.map((w)=>SizedBox(width:(b.maxWidth-12*(cols-1))/cols,child:w)).toList());
  });
}
Widget heading(String text)=>Padding(padding:const EdgeInsets.only(top:18,bottom:10),child:Text(text,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:20)));
void info(BuildContext context,String text)=>ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(text)));
Future<DateTime?> chooseDay(BuildContext context,DateTime initial,{bool future=false})=>showDatePicker(context:context,initialDate:initial,firstDate:DateTime(1900),lastDate:future?DateTime(2100):day(DateTime.now()));
Future<DateTime?> chooseMoment(BuildContext context,DateTime initial,{bool future=false}) async {
  final d=await chooseDay(context,initial,future:future);
  if(d==null||!context.mounted)return null;
  final t=await showTimePicker(context:context,initialTime:TimeOfDay.fromDateTime(initial));
  if(t==null)return null;
  return DateTime(d.year,d.month,d.day,t.hour,t.minute);
}
Future<bool> confirmDelete(BuildContext context)=>showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:Text(tr('حذف التسجيل؟','Delete this record?')),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:Text(tr('إلغاء','Cancel'))),FilledButton(onPressed:()=>Navigator.pop(c,true),child:Text(tr('حذف','Delete')))])).then((x)=>x??false);
