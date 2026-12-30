import 'package:flutter/material.dart';

void main() => runApp(const DexterApp());

class DexterApp extends StatelessWidget {
  const DexterApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DEXTER LIBYA',
      theme: ThemeData.dark(useMaterial3: true),
      home: const MainPage(),
    );
  }
}

class VideoItem {
  String user; String caption; Color color; int likes; bool liked;
  List<String> comments;
  VideoItem(this.user, this.caption, this.color, this.likes) : liked=false, comments=[];
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});
  @override State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int tab = 0;
  final videos = [
    VideoItem('@dexter_libya','مرحبا بيك في دكستر ليبيا', Colors.deepPurple, 120),
    VideoItem('@ahmed','أول فيديو ليا 🔥', Colors.teal, 45),
    VideoItem('@libya','ليبيا يا غالية 🇱🇾', Colors.deepOrange, 890),
    VideoItem('@dexter_libya','اسحب لفوق للفيديو اللي بعده', Colors.blue, 12),
  ];
  final myVideos = <VideoItem>[];
  String myName = 'احمد بومخاطرة';
  String myUser = '@bwmkhtr8096';

  void openComments(VideoItem v){
    final c = TextEditingController();
    showModalBottomSheet(context: context, isScrollControlled: true, builder: (_) {
      return StatefulBuilder(builder: (ctx, setS) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: SizedBox(height: 450, child: Column(children: [
            const Padding(padding: EdgeInsets.all(12), child: Text('التعليقات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            Expanded(child: v.comments.isEmpty
              ? const Center(child: Text('مافيش تعليقات، كون أول واحد'))
              : ListView.builder(itemCount: v.comments.length, itemBuilder: (_,i)=>ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(myUser), subtitle: Text(v.comments[i])))),
            Row(children: [
              Expanded(child: TextField(controller: c, decoration: const InputDecoration(hintText: 'اكتب تعليق...', border: OutlineInputBorder()))),
              IconButton(icon: const Icon(Icons.send), onPressed: (){
                if(c.text.trim().isEmpty) return;
                setS(()=> v.comments.add(c.text.trim())); setState((){}); c.clear();
              })
            ])
          ])),
        );
      });
    });
  }

  void shareVideo(VideoItem v){
    showModalBottomSheet(context: context, builder: (_) => Column(mainAxisSize: MainAxisSize.min, children: [
      const Padding(padding: EdgeInsets.all(12), child: Text('مشاركة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
      ListTile(leading: const Icon(Icons.link), title: const Text('نسخ الرابط'), onTap: (){ Navigator.pop(context); msg('تم نسخ الرابط'); }),
      ListTile(leading: const Icon(Icons.bookmark), title: const Text('حفظ الفيديو'), onTap: (){ Navigator.pop(context); msg('تم الحفظ في حسابك'); }),
      ListTile(leading: const Icon(Icons.report), title: const Text('إبلاغ'), onTap: (){ Navigator.pop(context); msg('تم استلام البلاغ'); }),
    ]));
  }
  void msg(String s)=> ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

  Widget feed(){
    final all = [...myVideos, ...videos];
    return PageView.builder(
      scrollDirection: Axis.vertical, itemCount: all.length,
      itemBuilder: (_,i){
        final v = all[i];
        return Container(color: v.color, child: Stack(children: [
          Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.play_circle_fill, size: 90, color: Colors.white70),
            Text('فيديو ${i+1}', style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold)),
          ])),
          const Positioned(top: 50, left: 0, right: 0, child: Center(child: Text('DEXTER LIBYA', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)))),
          Positioned(right: 12, bottom: 110, child: Column(children: [
            IconButton(iconSize: 42, icon: Icon(Icons.favorite, color: v.liked ? Colors.red : Colors.white),
              onPressed: ()=> setState((){ v.liked=!v.liked; v.likes += v.liked?1:-1; })),
            Text('${v.likes}'),
            const SizedBox(height: 16),
            IconButton(iconSize: 40, icon: const Icon(Icons.comment), onPressed: ()=> openComments(v)),
            Text('${v.comments.length}'),
            const SizedBox(height: 16),
            IconButton(iconSize: 40, icon: const Icon(Icons.share), onPressed: ()=> shareVideo(v)),
            const Text('مشاركة'),
          ])),
          Positioned(left: 16, bottom: 30, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(v.user, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(v.caption),
          ])),
        ]));
      });
  }

  Widget searchPage(){
    String q='';
    return StatefulBuilder(builder: (_, setS)=> SafeArea(child: Column(children: [
      Padding(padding: const EdgeInsets.all(12), child: TextField(
        decoration: const InputDecoration(hintText: 'ابحث عن حساب أو فيديو...', prefixIcon: Icon(Icons.search), border: OutlineInputBorder()),
        onChanged: (s)=> setS(()=> q=s))),
      Expanded(child: ListView(children: videos.where((v)=> q.isEmpty || v.user.contains(q) || v.caption.contains(q)).map((v)=>
        ListTile(leading: CircleAvatar(backgroundColor: v.color, child: const Icon(Icons.play_arrow)),
          title: Text(v.user), subtitle: Text(v.caption),
          trailing: Text('❤️ ${v.likes}'),
          onTap: ()=> setState(()=> tab=0))).toList()))
    ])));
  }

  Widget uploadPage(){
    final cap = TextEditingController();
    return SafeArea(child: Padding(padding: const EdgeInsets.all(20), child: Column(children: [
      const Text('رفع فيديو جديد', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 30),
      Container(height: 220, width: double.infinity, color: Colors.grey[850],
        child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.video_library, size: 70), Text('اضغط اختيار فيديو من تلفونك')])),
      const SizedBox(height: 20),
      TextField(controller: cap, decoration: const InputDecoration(hintText: 'اكتب وصف الفيديو...', border: OutlineInputBorder())),
      const SizedBox(height: 20),
      ElevatedButton(onPressed: (){
        setState((){
          myVideos.insert(0, VideoItem(myUser, cap.text.isEmpty?'فيديو جديد مني':cap.text, Colors.pink, 0));
          tab=0;
        }); msg('تم رفع الفيديو، تلقاه أول واحد في الرئيسية');
      }, child: const Text('نشر الفيديو')),
    ])));
  }

  Widget messagesPage(){
    final chats = ['@dexter_libya','@ahmed','@libya'];
    return SafeArea(child: ListView.builder(itemCount: chats.length, itemBuilder: (_,i)=>
      ListTile(leading: const CircleAvatar(child: Icon(Icons.person)), title: Text(chats[i]),
        subtitle: const Text('اضغط باش تدردش'),
        onTap: ()=> Navigator.push(context, MaterialPageRoute(builder: (_)=> ChatPage(name: chats[i]))))));
  }

  Widget profilePage(){
    return SafeArea(child: Column(children: [
      const SizedBox(height: 20),
      const CircleAvatar(radius: 45, child: Icon(Icons.person, size: 50)),
      const SizedBox(height: 10),
      Text(myName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      Text(myUser),
      const SizedBox(height: 16),
      Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
        Column(children: [Text('${myVideos.length}', style: const TextStyle(fontWeight: FontWeight.bold)), const Text('فيديواتي')]),
        const Column(children: [Text('0', style: TextStyle(fontWeight: FontWeight.bold)), Text('متابِع')]),
        const Column(children: [Text('0', style: TextStyle(fontWeight: FontWeight.bold)), Text('أتابع')]),
      ]),
      const SizedBox(height: 16),
      ElevatedButton(onPressed: (){
        final c = TextEditingController(text: myName);
        showDialog(context: context, builder: (_)=> AlertDialog(title: const Text('تعديل الاسم'),
          content: TextField(controller: c),
          actions: [TextButton(onPressed: (){ setState(()=> myName=c.text); Navigator.pop(context); }, child: const Text('حفظ'))]));
      }, child: const Text('تعديل الحساب')),
      const Divider(),
      Expanded(child: myVideos.isEmpty ? const Center(child: Text('مازال ما رفعت حتى فيديو'))
        : GridView.builder(gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3),
            itemCount: myVideos.length,
            itemBuilder: (_,i)=> Container(color: myVideos[i].color, margin: const EdgeInsets.all(2),
              child: const Icon(Icons.play_arrow, size: 40))))
    ]));
  }

  @override Widget build(BuildContext context){
    final pages = [feed(), searchPage(), uploadPage(), messagesPage(), profilePage()];
    return Scaffold(body: pages[tab],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed, backgroundColor: Colors.black,
        currentIndex: tab, onTap: (i)=> setState(()=> tab=i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'بحث'),
          BottomNavigationBarItem(icon: Icon(Icons.add_box), label: 'رفع'),
          BottomNavigationBarItem(icon: Icon(Icons.message), label: 'رسائل'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'حسابي'),
        ]));
  }
}

class ChatPage extends StatefulWidget {
  final String name; const ChatPage({super.key, required this.name});
  @override State<ChatPage> createState()=> _ChatPageState();
}
class _ChatPageState extends State<ChatPage>{
  final msgs = <String>['مرحبا بيك في دكستر ليبيا 👋'];
  final c = TextEditingController();
  @override Widget build(BuildContext context)=> Scaffold(
    appBar: AppBar(title: Text(widget.name)),
    body: Column(children: [
      Expanded(child: ListView.builder(itemCount: msgs.length, itemBuilder: (_,i)=>
        Align(alignment: i==0?Alignment.centerLeft:Alignment.centerRight,
          child: Container(margin: const EdgeInsets.all(8), padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.deepPurple, borderRadius: BorderRadius.circular(14)),
            child: Text(msgs[i]))))),
      Row(children: [
        Expanded(child: TextField(controller: c, decoration: const InputDecoration(hintText: 'اكتب رسالة...'))),
        IconButton(icon: const Icon(Icons.send), onPressed: (){
          if(c.text.trim().isEmpty) return;
          setState(()=> msgs.add(c.text.trim())); c.clear();
        })
      ])
    ]));
}