import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;
import 'package:gal/gal.dart';
import 'package:just_audio/just_audio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';

String get currentUsername => FirebaseAuth.instance.currentUser?.email?.split('@').first ?? 'user';
const kGradient = LinearGradient(colors: [Color(0xFF00F2EA), Color(0xFF7B2FF7), Color(0xFFFF0050)], begin: Alignment.topLeft, end: Alignment.bottomRight);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const DexterApp());
}

class DexterApp extends StatelessWidget {
  const DexterApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DEXTER LIBYA',
      theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: const Color(0xFF0B0B1A), colorScheme: const ColorScheme.dark(primary: Color(0xFFFF0050), secondary: Color(0xFF00F2EA))),
      home: StreamBuilder<User?>(stream: FirebaseAuth.instance.authStateChanges(), builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        return snap.hasData ? const HomePage() : const LoginPage();
      }),
    );
  }
}


class LoginPage extends StatefulWidget { const LoginPage({super.key}); @override State<LoginPage> createState()=>_LoginPageState(); }
class _LoginPageState extends State<LoginPage>{
  final email=TextEditingController(); final pass=TextEditingController(); bool isLogin=true; bool loading=false;
  Future<void> submit() async {
    setState(()=>loading=true);
    try{
      if(isLogin){ await FirebaseAuth.instance.signInWithEmailAndPassword(email:email.text.trim(),password:pass.text.trim()); }
      else{
        final cred=await FirebaseAuth.instance.createUserWithEmailAndPassword(email:email.text.trim(),password:pass.text.trim());
        await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({'email':email.text.trim(),'username':email.text.trim().split('@').first,'time':FieldValue.serverTimestamp()});
      }
    } on FirebaseAuthException catch(e){
      String msg='صار خطأ، تأكد من الإيميل وكلمة السر';
      if(e.code=='user-not-found') msg='الإيميل هذا مش مسجل، دير حساب جديد';
      if(e.code=='wrong-password'||e.code=='invalid-credential') msg='كلمة السر غلط';
      if(e.code=='email-already-in-use') msg='الإيميل مسجل من قبل، سجل دخول';
      if(e.code=='weak-password') msg='كلمة السر ضعيفة، ديرها 6 حروف أو أكثر';
      if(e.code=='invalid-email') msg='الإيميل مش صح';
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(msg)));
    }
    if(mounted) setState(()=>loading=false);
  }
  @override Widget build(BuildContext context){
    return Scaffold(body:Container(decoration:const BoxDecoration(gradient:LinearGradient(colors:[Color(0xFF0B0B1A),Color(0xFF1A0533),Color(0xFF33001A)],begin:Alignment.topCenter,end:Alignment.bottomCenter)),
      child:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(28),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
        ShaderMask(shaderCallback:(r)=>kGradient.createShader(r),child:const Text('DEXTER LIBYA',style:TextStyle(fontSize:42,fontWeight:FontWeight.bold,color:Colors.white))),
        const SizedBox(height:8), const Text('برنامج عالمي 🌍 أي واحد يقدر يسجل',style:TextStyle(color:Colors.white70)),
        const SizedBox(height:40),
        TextField(controller:email,keyboardType:TextInputType.emailAddress,decoration:InputDecoration(hintText:'الإيميل',prefixIcon:const Icon(Icons.email),filled:true,fillColor:Colors.white12,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:BorderSide.none))),
        const SizedBox(height:16),
        TextField(controller:pass,obscureText:true,decoration:InputDecoration(hintText:'كلمة السر',prefixIcon:const Icon(Icons.lock),filled:true,fillColor:Colors.white12,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:BorderSide.none))),
        const SizedBox(height:24),
        Container(width:double.infinity,height:54,decoration:BoxDecoration(gradient:kGradient,borderRadius:BorderRadius.circular(16)),
          child:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:Colors.transparent,shadowColor:Colors.transparent,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16))),onPressed:loading?null:submit,child:Text(loading?'استنى...':(isLogin?'تسجيل دخول':'إنشاء حساب جديد'),style:const TextStyle(fontSize:18,color:Colors.white,fontWeight:FontWeight.bold)))),
        TextButton(onPressed:()=>setState(()=>isLogin=!isLogin),child:Text(isLogin?'ما عندكش حساب؟ دير حساب جديد':'عندك حساب؟ سجل دخول',style:const TextStyle(color:Color(0xFF00F2EA)))),
      ])))));
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int index = 0;
  String get username => currentUsername;

  Future<void> uploadVideo() async {
    final choice = await showModalBottomSheet<String>(context: context, builder: (_) => Column(mainAxisSize: MainAxisSize.min, children: [
      ListTile(leading: const Icon(Icons.videocam, size: 32), title: const Text('رفع فيديو'), onTap: () => Navigator.pop(context, 'video')),
      ListTile(leading: const Icon(Icons.library_music, size: 32), title: const Text('صورة مع أغنية 🎵'), onTap: () => Navigator.pop(context, 'photo')),
      const SizedBox(height: 20)]));
    if (choice == 'photo') return uploadPhotoWithSong();
    if (choice != 'video') return;
    final picked = await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (picked == null) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('جاري رفع الفيديو...')));
    try {
      final name = DateTime.now().millisecondsSinceEpoch.toString();
      final ref = FirebaseStorage.instance.ref('videos/$name.mp4');
      await ref.putFile(File(picked.path));
      await FirebaseFirestore.instance.collection('videos').add({'url': await ref.getDownloadURL(), 'type':'video','username':username,'likes':0,'time':FieldValue.serverTimestamp()});
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم رفع الفيديو ✅')));
      setState(() => index = 0);
    } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e'))); }
  }
  Future<void> uploadPhotoWithSong() async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (img == null) return;
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اخترت الصورة ✅ توا اختار الأغنية 🎵')));
    final audio = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (audio == null || audio.files.single.path == null) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('جاري الرفع...')));
    try {
      final name = DateTime.now().millisecondsSinceEpoch.toString();
      final imgRef = FirebaseStorage.instance.ref('photos/$name.jpg'); await imgRef.putFile(File(img.path));
      final audRef = FirebaseStorage.instance.ref('songs/$name.mp3'); await audRef.putFile(File(audio.files.single.path!));
      await FirebaseFirestore.instance.collection('videos').add({'url':await imgRef.getDownloadURL(),'audioUrl':await audRef.getDownloadURL(),'type':'photo','username':username,'likes':0,'time':FieldValue.serverTimestamp()});
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم الرفع ✅🎵')));
      setState(() => index = 0);
    } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e'))); }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const FeedPage(),
      const SearchPage(),
      const Center(child: Text('اضغط + لرفع فيديو')),
      const Center(child: Text('رسائل')),
      Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [CircleAvatar(radius:45,backgroundColor:const Color(0xFFFF0050),child:Text(username.isNotEmpty?username[0].toUpperCase():'?',style:const TextStyle(fontSize:36))),const SizedBox(height:16),Text('@$username',style:const TextStyle(fontSize:24,fontWeight:FontWeight.bold)),Text(FirebaseAuth.instance.currentUser?.email??'',style:const TextStyle(color:Colors.grey)),const SizedBox(height:24),ElevatedButton.icon(onPressed:()=>FirebaseAuth.instance.signOut(),icon:const Icon(Icons.logout),label:const Text('تسجيل خروج'))])),
    ];
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: const Color(0xFF0B0B1A), centerTitle: true, title: ShaderMask(shaderCallback:(r)=>kGradient.createShader(r),child:const Text('DEXTER LIBYA',style:TextStyle(fontWeight:FontWeight.bold,fontSize:30,color:Colors.white)))),
      body: pages[index],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF14142B),
        selectedItemColor: const Color(0xFF00F2EA),
        unselectedItemColor: Colors.grey,
        currentIndex: index,
        type: BottomNavigationBarType.fixed,
        onTap: (i) {
          if (i == 2) { uploadVideo(); } else { setState(() => index = i); }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'بحث'),
          BottomNavigationBarItem(icon: Icon(Icons.add_box), label: 'رفع'),
          BottomNavigationBarItem(icon: Icon(Icons.message), label: 'رسائل'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'حسابي'),
        ],
      ),
    );
  }
}


class SearchPage extends StatefulWidget{const SearchPage({super.key});@override State<SearchPage> createState()=>_SearchPageState();}
class _SearchPageState extends State<SearchPage>{String q='';@override Widget build(BuildContext context){return Column(children:[Padding(padding:const EdgeInsets.all(12),child:TextField(decoration:const InputDecoration(hintText:'ابحث باسم المستخدم...',prefixIcon:Icon(Icons.search),border:OutlineInputBorder()),onChanged:(v)=>setState(()=>q=v.trim().toLowerCase()))),Expanded(child:StreamBuilder<QuerySnapshot>(stream:FirebaseFirestore.instance.collection('videos').snapshots(),builder:(context,snap){if(!snap.hasData)return const Center(child:CircularProgressIndicator());final docs=snap.data!.docs.where((d){final m=d.data() as Map<String,dynamic>;return q.isEmpty||(m['username']??'').toString().toLowerCase().contains(q);}).toList();if(docs.isEmpty)return const Center(child:Text('ما لقينا شي'));return ListView(children:docs.map((d){final m=d.data() as Map<String,dynamic>;return ListTile(leading:Icon(m['type']=='photo'?Icons.library_music:Icons.play_circle,size:40),title:Text('@${m['username']??''}'),subtitle:Text('❤️ ${m['likes']??0}'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>Scaffold(body:VideoItem(doc:d)))));}).toList());}))]);}}

class FeedPage extends StatelessWidget {
  const FeedPage({super.key});
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('videos').orderBy('time', descending: true).snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snap.hasData || snap.data!.docs.isEmpty) return const Center(child: Text('ما فيش فيديوهات، ارفع أول فيديو'));
        final docs = snap.data!.docs;
        return PageView.builder(
          scrollDirection: Axis.vertical,
          itemCount: docs.length,
          itemBuilder: (context, i) => VideoItem(doc: docs[i]),
        );
      },
    );
  }
}

class VideoItem extends StatefulWidget {
  final QueryDocumentSnapshot doc;
  const VideoItem({super.key, required this.doc});
  @override
  State<VideoItem> createState() => _VideoItemState();
}

class _VideoItemState extends State<VideoItem> {
  VideoPlayerController? controller;
  bool liked = false;
  bool muted=false; bool showHeart=false; bool following=false; bool fav=false; bool showReactions=false; String? reaction; AudioPlayer? audioPlayer;

  String get url => (widget.doc.data() as Map<String, dynamic>)['url'] ?? '';
  String get username => (widget.doc.data() as Map<String, dynamic>)['username'] ?? 'user';
  String get type => (widget.doc.data() as Map<String,dynamic>)['type'] ?? 'video';
  String get audioUrl => (widget.doc.data() as Map<String,dynamic>)['audioUrl'] ?? '';
  int get likes => (widget.doc.data() as Map<String, dynamic>)['likes'] ?? 0;

  @override
  void initState() {
    super.initState();
    if(type=='photo'){ if(audioUrl.isNotEmpty){audioPlayer=AudioPlayer();audioPlayer!.setLoopMode(LoopMode.one);audioPlayer!.setUrl(audioUrl).then((_)=>audioPlayer!.play());} }
    else { controller=VideoPlayerController.networkUrl(Uri.parse(url))..initialize().then((_){if(mounted){setState((){});controller!.play();controller!.setLooping(true);}}); }
  }

  @override
  void dispose(){controller?.dispose();audioPlayer?.dispose();super.dispose();}


  void toggleMute(){setState(()=>muted=!muted);controller?.setVolume(muted?0:1);audioPlayer?.setVolume(muted?0:1);}
  Future<void> doubleTapLike()async{setState(()=>showHeart=true);if(!liked){setState(()=>liked=true);await widget.doc.reference.update({'likes':FieldValue.increment(1)});}Future.delayed(const Duration(milliseconds:700),(){if(mounted)setState(()=>showHeart=false);});}
  Future<void> toggleFollow()async{final ref=FirebaseFirestore.instance.collection('follows').doc('${currentUsername}_$username');setState(()=>following=!following);if(following){await ref.set({'from':currentUsername,'to':username,'time':FieldValue.serverTimestamp()});}else{await ref.delete();}}
  Future<void> toggleFav()async{final ref=FirebaseFirestore.instance.collection('favorites').doc('${currentUsername}_${widget.doc.id}');setState(()=>fav=!fav);if(fav){await ref.set({'username':currentUsername,'videoId':widget.doc.id,'url':url,'owner':username,'time':FieldValue.serverTimestamp()});}else{await ref.delete();}}
  Future<void> deleteVideo()async{final ok=await showDialog<bool>(context:context,builder:(_)=>AlertDialog(title:const Text('حذف؟'),content:const Text('متأكد؟'),actions:[TextButton(onPressed:()=>Navigator.pop(context,false),child:const Text('لا')),TextButton(onPressed:()=>Navigator.pop(context,true),child:const Text('ايه امسح'))]));if(ok!=true)return;try{await FirebaseStorage.instance.refFromURL(url).delete();}catch(_){}await widget.doc.reference.delete();}
  Future<void> pickReaction(String emoji,String name)async{final was=liked;setState((){reaction=emoji;showReactions=false;liked=true;});if(!was)await widget.doc.reference.update({'likes':FieldValue.increment(1)});await FirebaseFirestore.instance.collection('reactions').doc('${currentUsername}_${widget.doc.id}').set({'username':currentUsername,'videoId':widget.doc.id,'reaction':name,'emoji':emoji,'time':FieldValue.serverTimestamp()});}

  Future<void> shareVideo() async { try{ ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('جاري تجهيز المشاركة...'))); final res=await http.get(Uri.parse(url)); final file=File('${Directory.systemTemp.path}/dexter_share.${type=='photo'?'jpg':'mp4'}'); await file.writeAsBytes(res.bodyBytes); await Share.shareXFiles([XFile(file.path)],text:'DEXTER LIBYA @$username'); }catch(e){ if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('ما قدرش يشارك: $e'))); } }

  Future<void> downloadVideo() async { try{ ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('جاري التنزيل في الاستوديو...'))); if(!await Gal.hasAccess()) await Gal.requestAccess(); final res=await http.get(Uri.parse(url)); if(type=='photo'){await Gal.putImageBytes(res.bodyBytes,name:'dexter_${DateTime.now().millisecondsSinceEpoch}');}else{final f=File('${Directory.systemTemp.path}/dexter_${DateTime.now().millisecondsSinceEpoch}.mp4'); await f.writeAsBytes(res.bodyBytes); await Gal.putVideo(f.path);} if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم التنزيل ✅ في الاستوديو'))); }catch(e){ if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('ما قدرش ينزل: $e'))); } }

  void showComments() {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 16, right: 16, top: 16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('التعليقات', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          SizedBox(
            height: 250,
            child: StreamBuilder<QuerySnapshot>(
              stream: widget.doc.reference.collection('comments').orderBy('time').snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                return ListView(children: snap.data!.docs.map((d) {
                  final m = d.data() as Map<String, dynamic>;
                  return ListTile(title: Text('@${m['username'] ?? ''}'), subtitle: Text(m['text'] ?? ''));
                }).toList());
              },
            ),
          ),
          Row(children: [
            Expanded(child: TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'اكتب تعليق...'))),
            IconButton(icon: const Icon(Icons.send), onPressed: () async {
              if (ctrl.text.trim().isEmpty) return;
              await widget.doc.reference.collection('comments').add({'text': ctrl.text.trim(), 'username': currentUsername, 'time': FieldValue.serverTimestamp()});
              ctrl.clear();
            }),
          ]),
          const SizedBox(height: 16),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Positioned.fill(
        child: type=='photo' ? GestureDetector(onDoubleTap:doubleTapLike,onTap:(){if(audioPlayer!.playing){audioPlayer!.pause();}else{audioPlayer!.play();}},child:Image.network(url,fit:BoxFit.cover,width:double.infinity,height:double.infinity))
            : controller!=null&&controller!.value.isInitialized ? GestureDetector(onTap:()=>setState(()=>controller!.value.isPlaying?controller!.pause():controller!.play()),onDoubleTap:doubleTapLike,child:VideoPlayer(controller!)) : const Center(child:CircularProgressIndicator()),
      ),
      Positioned(
        right: 12, bottom: 80,
        child: Column(children: [
          GestureDetector(onTap:()=>setState(()=>showReactions=!showReactions),child:reaction!=null?Text(reaction!,style:const TextStyle(fontSize:40)):Icon(Icons.favorite,size:42,color:liked?Colors.red:Colors.white)),
          Text('$likes'),
          const SizedBox(height: 16),
          IconButton(iconSize: 40, icon: const Icon(Icons.comment), onPressed: showComments),
          const Text('تعليق'),
          const SizedBox(height: 16),
          IconButton(iconSize: 40, icon: const Icon(Icons.share), onPressed: shareVideo),
          const Text('مشاركة'),
          const SizedBox(height: 16),
          IconButton(iconSize: 40, icon: const Icon(Icons.download), onPressed: downloadVideo),
          const Text('تنزيل'),
          const SizedBox(height:16),
          IconButton(iconSize:40,icon:Icon(fav?Icons.star:Icons.star_border,color:fav?Colors.amber:Colors.white),onPressed:toggleFav),
          const Text('مفضلة'),
          if(username==currentUsername)...[const SizedBox(height:16),IconButton(iconSize:40,icon:const Icon(Icons.delete,color:Colors.red),onPressed:deleteVideo),const Text('حذف')],
        ]),
      ),
      
      if(showHeart)const Center(child:Icon(Icons.favorite,color:Colors.red,size:120)),
      if(type=='photo')const Positioned(left:16,bottom:60,child:Text('🎵 أغنية',style:TextStyle(fontSize:16))),
      if(controller!=null&&controller!.value.isInitialized)Positioned(left:0,right:0,bottom:0,child:VideoProgressIndicator(controller!,allowScrubbing:true,colors:const VideoProgressColors(playedColor:Color(0xFFFF0050)))),
      Positioned(top:16,right:16,child:CircleAvatar(backgroundColor:Colors.black54,radius:26,child:IconButton(iconSize:30,icon:Icon(muted?Icons.volume_off:Icons.volume_up,color:Colors.white),onPressed:toggleMute))),
      if(showReactions)Positioned(right:65,bottom:430,child:Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:8),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(30)),child:Row(mainAxisSize:MainAxisSize.min,children:[for(final r in [('❤️','قلب'),('😂','أضحكني'),('😢','حزين'),('😡','غاضب'),('👍','إعجاب'),('🫦','تلحق شوارب')])GestureDetector(onTap:()=>pickReaction(r.$1,r.$2),child:Padding(padding:const EdgeInsets.symmetric(horizontal:6),child:Text(r.$1,style:const TextStyle(fontSize:34))))]))),
      Positioned(left:16,bottom:24,child:Row(children:[Text('@$username',style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold)),const SizedBox(width:10),if(username!=currentUsername)ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:following?Colors.grey:const Color(0xFFFF0050)),onPressed:toggleFollow,child:Text(following?'تتابعه ✓':'متابعة +'))])),
    ]);
  }
}
