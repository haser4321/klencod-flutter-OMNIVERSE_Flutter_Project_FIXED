import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const OmniverseApp());
}

const Color ink = Color(0xFF263449);
const Color muted = Color(0xFF78869A);
const Color blue = Color(0xFF4779C8);
const Color pale = Color(0xFFF4F7FB);
const Color line = Color(0xFFE2E8F0);
const Color gold = Color(0xFFC49A4A);

class OmniverseApp extends StatelessWidget {
  const OmniverseApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'OMNIVERSE',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true, brightness: Brightness.light,
      scaffoldBackgroundColor: pale,
      colorScheme: ColorScheme.fromSeed(seedColor: blue, brightness: Brightness.light),
      appBarTheme: const AppBarTheme(backgroundColor: pale, foregroundColor: ink, elevation: 0),
      cardTheme: CardThemeData(color: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: line))),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: pale,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: blue)),
      ),
    ),
    home: const UniverseShell(),
  );
}

class Citizen {
  String id, name, role, home, personality;
  int age, health, happiness;
  bool alive;
  Citizen({required this.id, required this.name, required this.role, required this.home, this.personality='متوازن', this.age=25, this.health=100, this.happiness=70, this.alive=true});
  Map<String,dynamic> toJson()=>{'id':id,'name':name,'role':role,'home':home,'personality':personality,'age':age,'health':health,'happiness':happiness,'alive':alive};
  factory Citizen.fromJson(Map<String,dynamic> j)=>Citizen(id:j['id'],name:j['name'],role:j['role'],home:j['home'],personality:j['personality']??'متوازن',age:j['age']??25,health:j['health']??100,happiness:j['happiness']??70,alive:j['alive']??true);
}
class Nation {
  String id,name,capital,government;
  int population, treasury, food, stability, army;
  Nation({required this.id,required this.name,required this.capital,this.government='ملكية',this.population=12000,this.treasury=8500,this.food=6400,this.stability=78,this.army=900});
  Map<String,dynamic> toJson()=>{'id':id,'name':name,'capital':capital,'government':government,'population':population,'treasury':treasury,'food':food,'stability':stability,'army':army};
  factory Nation.fromJson(Map<String,dynamic> j)=>Nation(id:j['id'],name:j['name'],capital:j['capital'],government:j['government']??'ملكية',population:j['population']??0,treasury:j['treasury']??0,food:j['food']??0,stability:j['stability']??50,army:j['army']??0);
}
class WorldEvent {
  String title, detail, type, date;
  WorldEvent(this.title,this.detail,this.type,this.date);
  Map<String,dynamic> toJson()=>{'title':title,'detail':detail,'type':type,'date':date};
  factory WorldEvent.fromJson(Map<String,dynamic> j)=>WorldEvent(j['title'],j['detail'],j['type'],j['date']);
}

class WorldState extends ChangeNotifier {
  static const key='omniverse_world_v1';
  String worldName='أثيريا', era='العصر الأول';
  int day=1, year=124, population=28450, coins=48500, food=18200, energy=100;
  double speed=1;
  bool running=false;
  int selectedTab=0;
  final List<Citizen> citizens=[];
  final List<Nation> nations=[];
  final List<WorldEvent> events=[];
  Timer? timer;
  bool loaded=false;

  Future<void> load() async {
    final p=await SharedPreferences.getInstance();
    final raw=p.getString(key);
    if(raw==null){_seed();} else {
      try {
        final j=jsonDecode(raw);
        worldName=j['worldName']??worldName; era=j['era']??era; day=j['day']??1; year=j['year']??124;
        population=j['population']??28450; coins=j['coins']??48500; food=j['food']??18200; energy=j['energy']??100;
        citizens..clear()..addAll((j['citizens'] as List? ?? []).map((x)=>Citizen.fromJson(Map<String,dynamic>.from(x))));
        nations..clear()..addAll((j['nations'] as List? ?? []).map((x)=>Nation.fromJson(Map<String,dynamic>.from(x))));
        events..clear()..addAll((j['events'] as List? ?? []).map((x)=>WorldEvent.fromJson(Map<String,dynamic>.from(x))));
        if(nations.isEmpty) _seed();
      } catch (_) { _seed(); }
    }
    loaded=true; notifyListeners();
  }
  void _seed(){
    citizens..clear()
      ..add(Citizen(id:'c1',name:'أريان',role:'مزارع',home:'إيلورا',age:32,personality:'مجتهد'))
      ..add(Citizen(id:'c2',name:'ليانا',role:'معالجة',home:'إيلورا',age:27,personality:'رحيمة'))
      ..add(Citizen(id:'c3',name:'دارين',role:'حارس',home:'فالور',age:35,personality:'شجاع'))
      ..add(Citizen(id:'c4',name:'سيراف',role:'تاجر',home:'فالور',age:41,personality:'طموح'))
      ..add(Citizen(id:'c5',name:'ميريل',role:'باحثة',home:'إيلورا',age:22,personality:'فضولية'));
    nations..clear()
      ..add(Nation(id:'n1',name:'مملكة إيلورا',capital:'إيلورا',population:16400,treasury:29000,food:11000,army:540))
      ..add(Nation(id:'n2',name:'اتحاد فالور',capital:'فالور',government:'مجلس مدن',population:12050,treasury:19500,food:7200,army:360));
    events..clear()
      ..add(WorldEvent('استقرار الحضارات','بدأت الممالك تنظيم طرق التجارة بين المدن.','سياسة','السنة 124 · اليوم 1'))
      ..add(WorldEvent('موسم حصاد جيد','تحسنت وفرة الحبوب في السهول الوسطى.','طبيعة','السنة 124 · اليوم 1'));
  }
  Future<void> save() async {
    final p=await SharedPreferences.getInstance();
    await p.setString(key,jsonEncode(toJson()));
  }
  Map<String,dynamic> toJson()=>{'worldName':worldName,'era':era,'day':day,'year':year,'population':population,'coins':coins,'food':food,'energy':energy,'citizens':citizens.map((e)=>e.toJson()).toList(),'nations':nations.map((e)=>e.toJson()).toList(),'events':events.map((e)=>e.toJson()).toList()};
  Future<void> importJson(String raw) async {
    final j=jsonDecode(raw);
    worldName=j['worldName']??'عالم مستورد'; era=j['era']??'عصر مجهول'; day=j['day']??1; year=j['year']??1;
    population=j['population']??0; coins=j['coins']??0; food=j['food']??0; energy=j['energy']??100;
    citizens..clear()..addAll((j['citizens'] as List? ?? []).map((x)=>Citizen.fromJson(Map<String,dynamic>.from(x))));
    nations..clear()..addAll((j['nations'] as List? ?? []).map((x)=>Nation.fromJson(Map<String,dynamic>.from(x))));
    events..clear()..addAll((j['events'] as List? ?? []).map((x)=>WorldEvent.fromJson(Map<String,dynamic>.from(x))));
    await save(); notifyListeners();
  }
  void addEvent(String title,String detail,String type){
    events.insert(0,WorldEvent(title,detail,type,'السنة $year · اليوم $day'));
    if(events.length>300) events.removeLast();
  }
  void createCitizen(String name,String role,String home){
    citizens.add(Citizen(id:DateTime.now().microsecondsSinceEpoch.toString(),name:name,role:role,home:home));
    population++; addEvent('ظهور كائن جديد','تم إنشاء $name بصفته $role في $home.','خلق');
    save(); notifyListeners();
  }
  void createNation(String name,String capital){
    nations.add(Nation(id:DateTime.now().microsecondsSinceEpoch.toString(),name:name,capital:capital,population:500));
    addEvent('تأسيس حضارة','ظهرت $name وعاصمتها $capital.','سياسة');
    save(); notifyListeners();
  }
  void divineChange(String action){
    switch(action){
      case 'غيث مبارك': food+=2500; addEvent('غيث مبارك','أمطرت السماء وتحسنت المحاصيل.','معجزة'); break;
      case 'ازدهار': coins+=5000; nations.forEach((n)=>n.stability=(n.stability+8).clamp(0,100).toInt()); addEvent('ازدهار مفاجئ','ارتفعت الثروة والاستقرار في الحضارات.','معجزة'); break;
      case 'وباء': citizens.forEach((c){c.health=(c.health-15).clamp(0,100).toInt();}); addEvent('وباء غامض','انتشر مرض في بعض التجمعات.','كارثة'); break;
      case 'سلام': nations.forEach((n)=>n.stability=(n.stability+15).clamp(0,100).toInt()); addEvent('سلام شامل','تراجعت التوترات بين الحضارات.','معجزة'); break;
      case 'كسوف': addEvent('كسوف سماوي','غمر الظلام العالم لفترة وجيزة.','طبيعة'); break;
    }
    save(); notifyListeners();
  }
  void tick(){
    day++;
    if(day>30){day=1;year++;}
    food=(food-(population/30).round()).clamp(0,1<<30).toInt();
    coins+=nations.length*12;
    for(final n in nations){
      n.food=(n.food-(n.population/80).round()).clamp(0,1<<30).toInt();
      if(n.food<1000) n.stability=(n.stability-1).clamp(0,100).toInt();
      if(n.food>3000 && n.stability>60) n.population+=2;
    }
    if(day%7==0) addEvent('تقرير أسبوعي','استمرت الحياة اليومية في $worldName.','تاريخ');
    population=nations.fold<int>(0,(s,n)=>s+n.population);
    save(); notifyListeners();
  }
  void start(){
    running=true; timer?.cancel();
    timer=Timer.periodic(Duration(milliseconds:(1000/speed).round().clamp(80,5000).toInt()),(_)=>tick());
    notifyListeners();
  }
  void stop(){running=false;timer?.cancel();notifyListeners();}
  void setSpeed(double v){speed=v;if(running)start();else notifyListeners();}
  @override void dispose(){timer?.cancel();super.dispose();}
}

class UniverseShell extends StatefulWidget {
  const UniverseShell({super.key});
  @override State<UniverseShell> createState()=>_UniverseShellState();
}
class _UniverseShellState extends State<UniverseShell>{
  final WorldState state=WorldState();
  @override void initState(){super.initState();state.load();}
  @override void dispose(){state.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>AnimatedBuilder(
    animation:state,
    builder:(context,_){
      if(!state.loaded)return const Scaffold(body:Center(child:CircularProgressIndicator()));
      final pages=<Widget>[
        DashboardPage(state:state),
        MapPage(state:state),
        LifePage(state:state),
        CivilizationsPage(state:state),
        MorePage(state:state),
      ];
      return Directionality(textDirection:TextDirection.rtl,child:Scaffold(
        appBar:AppBar(
          title:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            const Text('OMNIVERSE',style:TextStyle(fontWeight:FontWeight.w900,letterSpacing:1.2,fontSize:19)),
            Text('${state.worldName}  ·  ${state.era}',style:const TextStyle(fontSize:11,color:muted,fontWeight:FontWeight.w500)),
          ]),
          actions:[
            IconButton(tooltip:'الأحداث',onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>EventsPage(state:state))),icon:const Icon(Icons.notifications_none_rounded)),
            IconButton(tooltip:'حفظ',onPressed:()=>state.save(),icon:const Icon(Icons.save_outlined)),
          ],
        ),
        body:pages[state.selectedTab],
        bottomNavigationBar:NavigationBar(
          selectedIndex:state.selectedTab,
          onDestinationSelected:(i)=>setState(()=>state.selectedTab=i),
          destinations:const[
            NavigationDestination(icon:Icon(Icons.dashboard_outlined),selectedIcon:Icon(Icons.dashboard),label:'الرئيسية'),
            NavigationDestination(icon:Icon(Icons.map_outlined),selectedIcon:Icon(Icons.map),label:'الخريطة'),
            NavigationDestination(icon:Icon(Icons.groups_outlined),selectedIcon:Icon(Icons.groups),label:'الحياة'),
            NavigationDestination(icon:Icon(Icons.account_balance_outlined),selectedIcon:Icon(Icons.account_balance),label:'الحضارات'),
            NavigationDestination(icon:Icon(Icons.grid_view_rounded),label:'المزيد'),
          ],
        ),
      ));
    },
  );
}

class DashboardPage extends StatelessWidget{
  final WorldState state; const DashboardPage({super.key,required this.state});
  @override Widget build(BuildContext context){
    return ListView(padding:const EdgeInsets.all(16),children:[
      Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFEEF4FF),Color(0xFFFFFFFF)]),borderRadius:BorderRadius.circular(22),border:Border.all(color:const Color(0xFFD9E5F8))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[const Icon(Icons.auto_awesome,color:gold),const SizedBox(width:8),const Text('المركز الإلهي',style:TextStyle(color:ink,fontSize:18,fontWeight:FontWeight.bold)),const Spacer(),_pill(state.running?'المحاكاة تعمل':'متوقفة',state.running?Colors.green:muted)]),
        const SizedBox(height:12),
        Text('السنة ${state.year} · اليوم ${state.day}',style:const TextStyle(color:muted)),
        const SizedBox(height:4),
        const Text('أنت تراقب عالماً جاهزاً، وكل قوانينه قابلة للتعديل.',style:TextStyle(color:ink,fontSize:14)),
        const SizedBox(height:16),
        Row(children:[
          Expanded(child:FilledButton.icon(onPressed:state.running?state.stop:state.start,icon:Icon(state.running?Icons.pause:Icons.play_arrow),label:Text(state.running?'إيقاف الزمن':'تشغيل الزمن'))),
          const SizedBox(width:8),
          OutlinedButton.icon(onPressed:()=>_speedDialog(context,state),icon:const Icon(Icons.speed),label:Text('×${state.speed.toStringAsFixed(0)}')),
        ]),
      ])),
      const SizedBox(height:14),
      GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:2,childAspectRatio:1.75,crossAxisSpacing:10,mainAxisSpacing:10,children:[
        _stat('السكان',_num(state.population),Icons.groups,color:blue),
        _stat('الثروة',_num(state.coins),Icons.monetization_on,color:gold),
        _stat('الغذاء',_num(state.food),Icons.grass,color:Colors.green),
        _stat('الحضارات','${state.nations.length}',Icons.castle,color:Colors.deepPurple),
      ]),
      const SizedBox(height:18),
      _sectionTitle('التدخلات الإلهية','تأثير فوري في العالم'),
      Wrap(spacing:8,runSpacing:8,children:[
        _godButton(context,'غيث مبارك',Icons.water_drop,state),
        _godButton(context,'ازدهار',Icons.trending_up,state),
        _godButton(context,'سلام',Icons.handshake,state),
        _godButton(context,'كسوف',Icons.nightlight_round,state),
        _godButton(context,'وباء',Icons.coronavirus,state),
      ]),
      const SizedBox(height:18),
      _sectionTitle('آخر الأحداث','سجل العالم'),
      ...state.events.take(4).map((e)=>_eventTile(e)),
      const SizedBox(height:12),
      OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>EventsPage(state:state))),icon:const Icon(Icons.history),label:const Text('فتح السجل الكامل')),
    ]);
  }
}

class MapPage extends StatelessWidget{
  final WorldState state; const MapPage({super.key,required this.state});
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[
    _sectionTitle('خريطة العالم','خريطة إيضاحية قابلة للتكبير والتحريك'),
    Container(height:360,clipBehavior:Clip.antiAlias,decoration:BoxDecoration(color:const Color(0xFFDCEAF0),borderRadius:BorderRadius.circular(20),border:Border.all(color:line)),child:InteractiveViewer(minScale:.7,maxScale:4,child:CustomPaint(size:const Size(700,500),painter:WorldMapPainter()))),
    const SizedBox(height:12),
    Wrap(spacing:8,runSpacing:8,children:const[
      _Legend(color:Color(0xFF79B77A),label:'سهول'),_Legend(color:Color(0xFF4C9A82),label:'غابات'),_Legend(color:Color(0xFF8D9FB2),label:'جبال'),_Legend(color:Color(0xFF77B7D5),label:'مياه'),
    ]),
    const SizedBox(height:14),
    _sectionTitle('المناطق المعروفة','بيانات العالم الافتراضي'),
    _infoRow('السهول الوسطى','منطقة زراعية · موارد غذائية'),
    _infoRow('غابة إيرين','غابات كثيفة · أخشاب وحياة برية'),
    _infoRow('جبال أور','مرتفعات · معادن وأحجار'),
    _infoRow('الساحل الأزرق','ساحل تجاري · صيد وملاحة'),
    const SizedBox(height:12),
    const Text('ملاحظة: الخريطة الحالية تمثيل بصري أولي للمناطق، وليست بعد محرراً جغرافياً بخلايا محفوظة.',style:TextStyle(color:muted,fontSize:12)),
  ]);
}

class WorldMapPainter extends CustomPainter{
  @override void paint(Canvas c,Size s){
    final p=Paint()..style=PaintingStyle.fill;
    c.drawRect(Offset.zero & s,Paint()..color=const Color(0xFF9BCBDE));
    final land=Path()..moveTo(s.width*.08,s.height*.25)..cubicTo(s.width*.16,s.height*.05,s.width*.40,s.height*.12,s.width*.48,s.height*.23)..cubicTo(s.width*.58,s.height*.30,s.width*.60,s.height*.44,s.width*.52,s.height*.56)..cubicTo(s.width*.43,s.height*.72,s.width*.25,s.height*.82,s.width*.13,s.height*.65)..cubicTo(s.width*.02,s.height*.54,s.width*.02,s.height*.36,s.width*.08,s.height*.25)..close();
    p.color=const Color(0xFF91C58B);c.drawPath(land,p);
    final land2=Path()..moveTo(s.width*.60,s.height*.18)..cubicTo(s.width*.74,s.height*.08,s.width*.91,s.height*.20,s.width*.93,s.height*.36)..cubicTo(s.width*.96,s.height*.55,s.width*.80,s.height*.72,s.width*.67,s.height*.65)..cubicTo(s.width*.55,s.height*.58,s.width*.54,s.height*.34,s.width*.60,s.height*.18)..close();
    p.color=const Color(0xFF78B68A);c.drawPath(land2,p);
    final forest=Paint()..color=const Color(0xFF4F9875);
    for(int i=0;i<36;i++){final x=s.width*(.12+(i*37%43)/100);final y=s.height*(.22+(i*19%48)/100);c.drawCircle(Offset(x,y),5,forest);}
    final mountain=Paint()..color=const Color(0xFF8296A8);
    for(int i=0;i<10;i++){final x=s.width*(.28+i*.035);final y=s.height*(.31+(i%3)*.035);final path=Path()..moveTo(x,y+18)..lineTo(x+15,y-12)..lineTo(x+30,y+18)..close();c.drawPath(path,mountain);}
    final river=Paint()..color=const Color(0xFF6CB5D5)..style=PaintingStyle.stroke..strokeWidth=7..strokeCap=StrokeCap.round;
    final rp=Path()..moveTo(s.width*.18,s.height*.18)..cubicTo(s.width*.28,s.height*.35,s.width*.32,s.height*.48,s.width*.48,s.height*.68)..cubicTo(s.width*.56,s.height*.78,s.width*.68,s.height*.73,s.width*.74,s.height*.58);c.drawPath(rp,river);
    _city(c,Offset(s.width*.32,s.height*.43),'إيلورا');_city(c,Offset(s.width*.72,s.height*.43),'فالور');
  }
  void _city(Canvas c,Offset o,String name){
    c.drawCircle(o,12,Paint()..color=Colors.white);c.drawCircle(o,8,Paint()..color=const Color(0xFFB8873B));
    final tp=TextPainter(text:TextSpan(text:name,style:const TextStyle(color:Color(0xFF263449),fontSize:14,fontWeight:FontWeight.bold)),textDirection:TextDirection.rtl)..layout();tp.paint(c,Offset(o.dx-tp.width/2,o.dy+17));
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate)=>false;
}

class LifePage extends StatelessWidget{
  final WorldState state; const LifePage({super.key,required this.state});
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[
    _sectionTitle('الحياة والكائنات','إدارة السكان والشخصيات المسجلة'),
    FilledButton.icon(onPressed:()=>_createCitizen(context,state),icon:const Icon(Icons.person_add_alt_1),label:const Text('خلق كائن جديد')),
    const SizedBox(height:12),
    ...state.citizens.map((c)=>Card(child:ListTile(leading:CircleAvatar(backgroundColor:const Color(0xFFEAF0FA),child:Icon(c.alive?Icons.person:Icons.person_off,color:blue)),title:Text(c.name,style:const TextStyle(fontWeight:FontWeight.bold,color:ink)),subtitle:Text('${c.role} · ${c.home} · العمر ${c.age}',style:const TextStyle(color:muted)),trailing:PopupMenuButton<String>(onSelected:(v){if(v=='heal')c.health=100;if(v=='age')c.age++;if(v=='delete'){state.citizens.remove(c);state.population=(state.population-1).clamp(0,1<<30).toInt();}state.addEvent('تعديل كائن','تم تعديل ${c.name}.','إلهي');state.save();state.notifyListeners();},itemBuilder:(_)=>const[PopupMenuItem(value:'heal',child:Text('شفاء كامل')),PopupMenuItem(value:'age',child:Text('زيادة العمر سنة')),PopupMenuItem(value:'delete',child:Text('حذف الكائن'))])))),
    const SizedBox(height:8),
    const Text('المحاكاة السكانية الحالية تمثل سجلات أفراد مختارة، بينما إجمالي سكان الحضارات يُدار كقيمة مجمعة.',style:TextStyle(color:muted,fontSize:12)),
  ]);
}

class CivilizationsPage extends StatelessWidget{
  final WorldState state; const CivilizationsPage({super.key,required this.state});
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[
    _sectionTitle('الحضارات','الدول والمدن والموارد والاستقرار'),
    FilledButton.icon(onPressed:()=>_createNation(context,state),icon:const Icon(Icons.add_business),label:const Text('تأسيس حضارة')),
    const SizedBox(height:12),
    ...state.nations.map((n)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[const Icon(Icons.account_balance,color:gold),const SizedBox(width:8),Expanded(child:Text(n.name,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16,color:ink))),_pill('${n.stability}% استقرار',n.stability>60?Colors.green:Colors.orange)]),
      const SizedBox(height:8),Text('العاصمة: ${n.capital} · نظام الحكم: ${n.government}',style:const TextStyle(color:muted)),
      const SizedBox(height:10),
      Wrap(spacing:14,runSpacing:8,children:[_mini('السكان',_num(n.population)),_mini('الخزينة',_num(n.treasury)),_mini('الغذاء',_num(n.food)),_mini('الجيش',_num(n.army))]),
      const SizedBox(height:8),
      Row(children:[
        TextButton(onPressed:(){n.treasury+=1000;state.addEvent('منحة إلهية','أضيفت 1000 عملة إلى ${n.name}.','اقتصاد');state.save();state.notifyListeners();},child:const Text('منح 1000 عملة')),
        TextButton(onPressed:(){n.stability=100;state.addEvent('استقرار مفروض','أعيد استقرار ${n.name}.','إلهي');state.save();state.notifyListeners();},child:const Text('فرض الاستقرار')),
      ])
    ])))),
  ]);
}

class MorePage extends StatelessWidget{
  final WorldState state; const MorePage({super.key,required this.state});
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[
    _sectionTitle('أنظمة الكون','الأدوات الإدارية والإلهية'),
    _menu(context,'الزمن والمحاكاة','التحكم بسرعة مرور الأيام',Icons.schedule,()=>_speedDialog(context,state)),
    _menu(context,'الأحداث والتاريخ','سجل الأحداث والتدخلات',Icons.history,()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>EventsPage(state:state)))),
    _menu(context,'الأوامر الإلهية','تأثيرات فورية في العالم',Icons.auto_awesome,()=>_divineDialog(context,state)),
    _menu(context,'الإحصائيات','مؤشرات العالم والحضارات',Icons.query_stats,()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>StatsPage(state:state)))),
    _menu(context,'الحفظ والاستيراد','نسخ العالم بصيغة JSON',Icons.save_alt,()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>BackupPage(state:state)))),
    _menu(context,'إعدادات العالم','اسم العالم والعصر',Icons.tune,()=>_worldSettings(context,state)),
    const SizedBox(height:14),
    const Card(child:Padding(padding:EdgeInsets.all(14),child:Text('OMNIVERSE V1 · محاكاة محلية دون اتصال بالإنترنت. هذه النسخة تتضمن نواة تشغيل أولية وأنظمة إدارة قابلة للتوسعة؛ بعض الأنظمة المتقدمة مثل محرر التضاريس التفصيلي والذكاء الفردي والحروب التكتيكية ما زالت خارج التنفيذ الحالي.',style:TextStyle(color:muted,height:1.6)))),
  ]);
}

class EventsPage extends StatelessWidget{
  final WorldState state; const EventsPage({super.key,required this.state});
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('سجل الأحداث')),body:ListView(padding:const EdgeInsets.all(16),children:state.events.isEmpty?[const Center(child:Text('لا توجد أحداث'))]:state.events.map(_eventTile).toList()));
}
class StatsPage extends StatelessWidget{
  final WorldState state; const StatsPage({super.key,required this.state});
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('إحصائيات العالم')),body:ListView(padding:const EdgeInsets.all(16),children:[
    _stat('إجمالي السكان',_num(state.population),Icons.groups),
    _stat('عدد الحضارات','${state.nations.length}',Icons.castle),
    _stat('الكائنات المسجلة','${state.citizens.length}',Icons.person),
    _stat('الأحداث المسجلة','${state.events.length}',Icons.history),
    _stat('الثروة العامة',_num(state.coins),Icons.monetization_on),
    _stat('مخزون الغذاء',_num(state.food),Icons.grass),
  ]));
}
class BackupPage extends StatelessWidget{
  final WorldState state; const BackupPage({super.key,required this.state});
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('الحفظ والاستيراد')),body:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    const Text('يمكنك نسخ ملف العالم بصيغة JSON وحفظه خارج التطبيق، ثم استيراده لاحقاً.',style:TextStyle(color:muted,height:1.5)),
    const SizedBox(height:16),
    FilledButton.icon(onPressed:()async{await state.save();await Clipboard.setData(ClipboardData(text:jsonEncode(state.toJson())));if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم نسخ نسخة العالم إلى الحافظة')));},icon:const Icon(Icons.copy),label:const Text('نسخ نسخة احتياطية JSON')),
    const SizedBox(height:10),
    OutlinedButton.icon(onPressed:()async{final controller=TextEditingController();final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('استيراد العالم'),content:TextField(controller:controller,maxLines:6,decoration:const InputDecoration(hintText:'الصق بيانات JSON هنا')),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('إلغاء')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('استيراد'))]));if(ok==true){try{await state.importJson(controller.text);if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم استيراد العالم')));}catch(_){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذر قراءة ملف JSON')));}}controller.dispose();},icon:const Icon(Icons.input),label:const Text('استيراد JSON')),
  ])));
}

class _Legend extends StatelessWidget{
  final Color color;final String label;const _Legend({required this.color,required this.label});
  @override Widget build(BuildContext context)=>Row(mainAxisSize:MainAxisSize.min,children:[Container(width:10,height:10,decoration:BoxDecoration(color:color,borderRadius:BorderRadius.circular(3))),const SizedBox(width:5),Text(label,style:const TextStyle(color:muted,fontSize:12))]);
}
Widget _sectionTitle(String title,String subtitle)=>Padding(padding:const EdgeInsets.only(bottom:12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(color:ink,fontSize:19,fontWeight:FontWeight.bold)),Text(subtitle,style:const TextStyle(color:muted,fontSize:12))]));
Widget _stat(String title,String value,IconData icon,{Color color=blue})=>Card(child:Padding(padding:const EdgeInsets.all(13),child:Row(children:[Container(padding:const EdgeInsets.all(9),decoration:BoxDecoration(color:color.withOpacity(.10),borderRadius:BorderRadius.circular(12)),child:Icon(icon,color:color)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(color:muted,fontSize:11)),Text(value,style:const TextStyle(color:ink,fontSize:17,fontWeight:FontWeight.bold))]))])));
Widget _pill(String text,Color color)=>Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:5),decoration:BoxDecoration(color:color.withOpacity(.10),borderRadius:BorderRadius.circular(20)),child:Text(text,style:TextStyle(color:color,fontSize:11,fontWeight:FontWeight.bold)));
Widget _mini(String label,String value)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:const TextStyle(color:muted,fontSize:11)),Text(value,style:const TextStyle(color:ink,fontWeight:FontWeight.bold))]);
Widget _infoRow(String a,String b)=>Card(child:ListTile(leading:const Icon(Icons.place_outlined,color:blue),title:Text(a,style:const TextStyle(color:ink)),subtitle:Text(b,style:const TextStyle(color:muted))));
Widget _eventTile(WorldEvent e)=>Card(child:ListTile(leading:CircleAvatar(backgroundColor:const Color(0xFFEEF3FB),child:const Icon(Icons.auto_awesome,color:blue,size:18)),title:Text(e.title,style:const TextStyle(color:ink,fontWeight:FontWeight.bold)),subtitle:Text('${e.detail}\n${e.date} · ${e.type}',style:const TextStyle(color:muted,height:1.4))));
Widget _menu(BuildContext c,String title,String sub,IconData icon,VoidCallback onTap)=>Card(child:ListTile(onTap:onTap,leading:Icon(icon,color:blue),title:Text(title,style:const TextStyle(color:ink,fontWeight:FontWeight.w600)),subtitle:Text(sub,style:const TextStyle(color:muted)),trailing:const Icon(Icons.chevron_left,color:muted)));
String _num(int n)=>n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'),(_)=>',');

Widget _godButton(BuildContext c,String name,IconData icon,WorldState s)=>ActionChip(avatar:Icon(icon,size:17,color:blue),label:Text(name),onPressed:()=>s.divineChange(name));
void _speedDialog(BuildContext c,WorldState s){
  showDialog(context:c,builder:(ctx)=>AlertDialog(title:const Text('سرعة الزمن'),content:Column(mainAxisSize:MainAxisSize.min,children:[
    for(final v in [0.0,1.0,5.0,20.0,100.0])ListTile(title:Text(v==0?'إيقاف': '×${v.toInt()}'),leading:Icon(v==0?Icons.pause:Icons.speed),onTap:(){if(v==0)s.stop();else{s.setSpeed(v);if(!s.running)s.start();}Navigator.pop(ctx);}),
  ])));
}
void _divineDialog(BuildContext c,WorldState s){
  showModalBottomSheet(context:c,showDragHandle:true,builder:(ctx)=>SafeArea(child:Wrap(children:[
    for(final a in ['غيث مبارك','ازدهار','سلام','كسوف','وباء'])ListTile(leading:const Icon(Icons.auto_awesome,color:gold),title:Text(a),onTap:(){s.divineChange(a);Navigator.pop(ctx);}),
  ])));
}
void _createCitizen(BuildContext c,WorldState s){
  final name=TextEditingController(),role=TextEditingController(text:'مدني'),home=TextEditingController(text:'إيلورا');
  showDialog(context:c,builder:(ctx)=>AlertDialog(title:const Text('خلق كائن'),content:Column(mainAxisSize:MainAxisSize.min,children:[
    TextField(controller:name,decoration:const InputDecoration(labelText:'الاسم')),
    const SizedBox(height:8),TextField(controller:role,decoration:const InputDecoration(labelText:'الدور أو المهنة')),
    const SizedBox(height:8),TextField(controller:home,decoration:const InputDecoration(labelText:'مكان الإقامة')),
  ]),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('إلغاء')),FilledButton(onPressed:(){if(name.text.trim().isNotEmpty){s.createCitizen(name.text.trim(),role.text.trim(),home.text.trim());Navigator.pop(ctx);}},child:const Text('خلق'))]));
}
void _createNation(BuildContext c,WorldState s){
  final name=TextEditingController(),capital=TextEditingController();
  showDialog(context:c,builder:(ctx)=>AlertDialog(title:const Text('تأسيس حضارة'),content:Column(mainAxisSize:MainAxisSize.min,children:[
    TextField(controller:name,decoration:const InputDecoration(labelText:'اسم الحضارة')),
    const SizedBox(height:8),TextField(controller:capital,decoration:const InputDecoration(labelText:'العاصمة')),
  ]),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('إلغاء')),FilledButton(onPressed:(){if(name.text.trim().isNotEmpty&&capital.text.trim().isNotEmpty){s.createNation(name.text.trim(),capital.text.trim());Navigator.pop(ctx);}},child:const Text('إنشاء'))]));
}
void _worldSettings(BuildContext c,WorldState s){
  final name=TextEditingController(text:s.worldName);
  showDialog(context:c,builder:(ctx)=>AlertDialog(title:const Text('إعدادات العالم'),content:TextField(controller:name,decoration:const InputDecoration(labelText:'اسم العالم')),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('إلغاء')),FilledButton(onPressed:(){if(name.text.trim().isNotEmpty){s.worldName=name.text.trim();s.addEvent('تغيير اسم العالم','أصبح اسم العالم ${s.worldName}.','نظام');s.save();s.notifyListeners();}Navigator.pop(ctx);},child:const Text('حفظ'))]));
}