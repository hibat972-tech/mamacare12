import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../app.dart';
import '../../core/page_art.dart';
import '../../core/page_background.dart';
import '../../core/strings.dart';
import '../checkin/checkin_screen.dart';
import '../community/community_screen.dart';
import '../library/library_screen.dart';
import '../support/support_screen.dart';
import '../onboarding/profile_screen.dart';
import '../progress/progress_screen.dart';
import '../screening/epds_screen.dart';
import '../suggestions/suggestions_screen.dart';
import '../family/family_logic.dart';
import '../family/family_ui.dart';
import '../family/journey_screen.dart';
import '../family/baby_tracker_screen.dart';
import '../family/journal_screen.dart';
import '../family/report_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key,required this.profile,required this.onProfileChanged});
  final Map<String,dynamic> profile;
  final VoidCallback onProfileChanged;
  @override Widget build(BuildContext context) {
    final birth=DateTime.tryParse(profile['delivery_date']?.toString()??'');
    void open(Widget page)=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>page));
    FeatureTile tile(IconData i,String t,String sub,Color c,Widget screen,{bool round=true})=>FeatureTile(icon:i,title:t,subtitle:sub,color:c,onTap:()=>open(screen),round:round);
    return Scaffold(extendBodyBehindAppBar:true,appBar:AppBar(title:const Text('MamaCare',style:TextStyle(fontWeight:FontWeight.w800)),actions:[
      const LanguageToggle(),IconButton(tooltip:S.t('editProfile'),onPressed:()=>open(ProfileScreen(initial:profile,onSaved:onProfileChanged)),icon:const Icon(Icons.account_circle_outlined)),
      TextButton(onPressed:()=>Supabase.instance.client.auth.signOut(),child:Text(S.t('signOut'))),
    ]),body:PageBackground(variant:3,child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:1050),child:ListView(padding:const EdgeInsets.all(20),children:[
      Container(padding:const EdgeInsets.symmetric(horizontal:22,vertical:18),decoration:BoxDecoration(borderRadius:BorderRadius.circular(30),gradient:const LinearGradient(colors:[Color(0xFF705182),Color(0xFF9F7BAA)])),child:Row(children:[
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(S.t('welcome'),style:const TextStyle(fontSize:26,fontWeight:FontWeight.bold,color:Colors.white)),
          const SizedBox(height:6),Text(birth!=null?ageLabel(birth,DateTime.now()):tr('رحلتك تبدأ هنا','Your journey starts here'),style:const TextStyle(color:Colors.white,fontSize:16)),
          const SizedBox(height:14),FilledButton.icon(style:FilledButton.styleFrom(backgroundColor:Colors.white,foregroundColor:const Color(0xFF684C80)),onPressed:()=>open(birth==null?ProfileScreen(initial:profile,onSaved:onProfileChanged):JourneyScreen(birth:birth)),icon:const Icon(Icons.auto_awesome_rounded),label:Text(tr('رحلتنا هذا الشهر','Our journey this month'))),
        ])),const SizedBox(width:8),const PageArt(ArtKind.home,size:94),
      ])),
      heading(tr('لكِ اليوم','For you today')),
      Panel(child:Row(children:[Container(width:56,height:56,decoration:BoxDecoration(color:const Color(0xFFF6DDE9),borderRadius:BorderRadius.circular(18)),child:const Icon(Icons.favorite_rounded,size:32,color:Color(0xFF9C567B))),const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(S.t('dailyCheckin'),style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold)),Text(S.t('checkinSub'))])),IconButton.filled(onPressed:()=>open(const CheckinScreen()),tooltip:S.t('dailyCheckin'),icon:const Icon(Icons.arrow_forward))])),
      const SizedBox(height:12),
      TileGrid(children:[
        tile(Icons.lightbulb_rounded,S.t('todaySuggestions'),S.t('suggestionsCardSub'),const Color(0xFFFFEAC4),const SuggestionsScreen()),
        tile(Icons.insights_rounded,S.t('progress'),S.t('progressCardSub'),const Color(0xFFE0F0E3),const ProgressScreen(),round:false),
        tile(Icons.edit_note_rounded,tr('مفكرتي الخاصة','My private journal'),tr('أفكارك ومشاعرك، لكِ فقط','Your thoughts, just for you'),const Color(0xFFF3E1F2),const JournalScreen()),
        tile(Icons.favorite_border_rounded,tr('استبيان العافية','Well-being questionnaire'),tr('10 أسئلة قصيرة','10 short questions'),const Color(0xFFFFE4E7),const EpdsScreen()),
        tile(Icons.picture_as_pdf_outlined,tr('تقرير للطبيبة','Clinician report'),tr('ملخص تختارين محتواه','Choose what to export'),const Color(0xFFE1E9F6),const ReportScreen(),round:false),
      ]),
      if(birth!=null)...[
        heading(tr('طفلي','My baby')),
        Panel(color:const Color(0xFFE1F0EA),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[const CircleAvatar(radius:28,backgroundColor:Colors.white,child:Icon(Icons.child_care_rounded,color:Color(0xFF3D765C),size:35)),const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(tr('لوحة الطفل','Baby dashboard'),style:const TextStyle(fontWeight:FontWeight.bold,fontSize:21)),Text(tr('الرضعات، النوم، الحفاضات، النمو والمواعيد','Feeds, sleep, diapers, growth & appointments'))]))]),
          const SizedBox(height:14),Wrap(spacing:14,runSpacing:12,children:[for(final item in <MapEntry<IconData,String>>[MapEntry(Icons.local_drink_rounded,tr('رضعات','Feeds')),MapEntry(Icons.bedtime_rounded,tr('نوم','Sleep')),MapEntry(Icons.water_drop_rounded,tr('حفاضات','Diapers')),MapEntry(Icons.monitor_weight_outlined,tr('وزن','Weight')),MapEntry(Icons.vaccines_rounded,tr('مطاعيم','Vaccines')),MapEntry(Icons.medication_rounded,tr('مواعيد','Schedule'))]) Chip(avatar:Icon(item.key,size:18),label:Text(item.value))]),
          const SizedBox(height:8),Text(tr('راجعي مواعيد المطاعيم والرعاية مع المركز الصحي، ثم أدخلي مواعيدك في المنظم.','Review vaccinations and care appointments with your clinic, then enter your own schedule.'),style:const TextStyle(fontSize:13)),const SizedBox(height:8),FilledButton.icon(onPressed:()=>open(BabyTrackerScreen(birth:birth)),icon:const Icon(Icons.dashboard_customize_rounded),label:Text(tr('افتحي لوحة الطفل','Open baby dashboard'))),
        ])),
      ],
      heading(tr('اكتشفي وتواصلي','Explore & connect')),
      TileGrid(children:[
        tile(Icons.menu_book_rounded,tr('مكتبة المعرفة','Knowledge library'),tr('معلومات منظمة حسب احتياجك','Browse useful information'),const Color(0xFFDDEDF9),const LibraryScreen(),round:false),
        tile(Icons.groups_rounded,tr('مجتمع الأمهات','Mothers community'),tr('مساحة عامة للتشجيع','Shared space for encouragement'),const Color(0xFFEDE4F5),const CommunityScreen()),
        tile(Icons.volunteer_activism_rounded,tr('الدعم والمساعدة','Support and help'),tr('خطوات للحصول على الدعم','Find support'),const Color(0xFFFFE4E7),const SupportScreen(),round:false),
      ]),
      const SizedBox(height:16),Text(S.t('demoNote'),style:Theme.of(context).textTheme.bodySmall),
    ])))));
  }
}
