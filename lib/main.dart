
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

const String imageKitPrivateKey = 'private_nwSW350ciVYkPhbLQ53BzG92jBA=';
const String imageKitPublicKey = 'public_nC6h/KNGASomC6BEClZcM5Ys5hQ=';

Future<void> main() async {
WidgetsFlutterBinding.ensureInitialized();
await Firebase.initializeApp(options: const FirebaseOptions(apiKey: 'AIzaSyD87NYJBqE50AGZAE68ry4e5Ql1bj8Hd6A', appId: '1:957014357449:android:16d3dcd6dee02400fb2418', messagingSenderId: '957014357449', projectId: 'dexter-libya', storageBucket: 'dexter-libya.firebasestorage.app'));
runApp(const DexterApp());
}

class DexterApp extends StatelessWidget {
const DexterApp({super.key});
@override
Widget build(BuildContext context) => MaterialApp(
debugShowCheckedModeBanner: false,
title: 'DEXTER LIBYA',
theme: ThemeData.dark(useMaterial3: true),
home: const HomePage(),
);
}

class HomePage extends StatefulWidget {
const HomePage({super.key});
@override
State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
int index = 0;
final pages = const [FeedPage(), SearchPage(), UploadPage(), MessagesPage(), ProfilePage()];
@override
Widget build(BuildContext context) => Scaffold(
body: pages[index],
bottomNavigationBar: BottomNavigationBar(
currentIndex: index,
onTap: (i) => setState(() => index = i),
type: BottomNavigationBarType.fixed,
backgroundColor: Colors.black,
selectedItemColor: Colors.white,
unselectedItemColor: Colors.grey,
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

class FeedPage extends StatelessWidget {
const FeedPage({super.key});
@override
Widget build(BuildContext context) {
return StreamBuilder<QuerySnapshot>(
stream: FirebaseFirestore.instance.collection('posts').orderBy('time', descending: true).snapshots(),
builder: (context, snap) {
if (!snap.hasData) return const Center(child: CircularProgressIndicator());
if (snap.data!.docs.isEmpty) return const Center(child: Text('مافيش منشورات توا ارفع أول فيديو من +', textAlign: TextAlign.center));
return PageView.builder(
scrollDirection: Axis.vertical,
itemCount: snap.data!.docs.length,
itemBuilder: (context, i) => PostView(doc: snap.data!.docs[i]),
);
},
);
}
}

class PostView extends StatefulWidget {
final QueryDocumentSnapshot doc;
const PostView({super.key, required this.doc});
@override
State<PostView> createState() => _PostViewState();
}

class _PostViewState extends State<PostView> {
VideoPlayerController? controller;
bool downloading = false;
@override
void initState() {
super.initState();
final data = widget.doc.data() as Map<String, dynamic>;
if (data['type'] == 'video') {
controller = VideoPlayerController.networkUrl(Uri.parse(data['url']))..initialize().then((_) { controller!.setLooping(true); controller!.play(); setState(() {}); });
}
}
@override
void dispose() { controller?.dispose(); super.dispose(); }

Future<void> sharePost() async {
final data = widget.doc.data() as Map<String, dynamic>;
await Clipboard.setData(ClipboardData(text: data['url'].toString()));
if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم نسخ رابط الفيديو، الصقه في واتساب أو أي مكان')));
}

Future<void> downloadPost() async {
if (downloading) return;
final data = widget.doc.data() as Map<String, dynamic>;
setState(() => downloading = true);
ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('قاعد ينزل... استنى شوية')));
try {
final url = data['url'].toString();
final ext = data['type'] == 'image' ? 'jpg' : 'mp4';
final dir = Directory('/storage/emulated/0/Download/DEXTER_LIBYA');
if (!await dir.exists()) await dir.create(recursive: true);
final file = File(' ${dir.path}/dexter_${DateTime.now().millisecondsSinceEpoch}.$ext');
final client = HttpClient();
final req = await client.getUrl(Uri.parse(url));
final res = await req.close();
if (res.statusCode != 200) throw Exception('status ${res.statusCode}');
await res.pipe(file.openWrite());
client.close();
if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم التنزيل، تلقاه في ملف التنزيلات Download / DEXTER_LIBYA')));
} catch (e) {
await Clipboard.setData(ClipboardData(text: (widget.doc.data() as Map<String, dynamic>)['url'].toString()));
if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ما قدرش ينزل طول، نسختلك الرابط الصقه في المتصفح: $e')));
}
if (mounted) setState(() => downloading = false);
}

void showComments() {
final text = TextEditingController();
showModalBottomSheet(context: context, isScrollControlled: true, builder: (_) => Padding(
padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
child: SizedBox(height: 450, child: Column(children: [
const Padding(padding: EdgeInsets.all(12), child: Text('التعليقات', style: TextStyle(fontSize: 20))),
Expanded(child: StreamBuilder<QuerySnapshot>(
stream: widget.doc.reference.collection('comments').orderBy('time').snapshots(),
builder: (c, s) => !s.hasData ? const Center(child: CircularProgressIndicator()) : ListView(children: s.data!.docs.map((d) => ListTile(title: Text(d['user'] ?? ''), subtitle: Text(d['text'] ?? ''))).toList()),
)),
Row(children: [
Expanded(child: TextField(controller: text, decoration: const InputDecoration(hintText: 'اكتب تعليق...'))),
IconButton(icon: const Icon(Icons.send), onPressed: () async {
if (text.text.trim().isEmpty) return;
await widget.doc.reference.collection('comments').add({'user': '@bwmkhtr8096', 'text': text.text.trim(), 'time': FieldValue.serverTimestamp()});
text.clear();
}),
]),
])),
));
}

@override
Widget build(BuildContext context) {
final data = widget.doc.data() as Map<String, dynamic>;
return Stack(children: [
Positioned.fill(child: data['type'] == 'image' ? Image.network(data['url'], fit: BoxFit.cover) : (controller != null && controller!.value.isInitialized ? GestureDetector(onTap: () => setState(() => controller!.value.isPlaying ? controller!.pause() : controller!.play()), child: VideoPlayer(controller!)) : const Center(child: CircularProgressIndicator()))),
const Positioned(top: 50, left: 0, right: 0, child: Text('DEXTER LIBYA', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold))),
Positioned(left: 16, bottom: 30, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
Text(data['user'] ?? '@bwmkhtr8096', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
Text(data['caption'] ?? ''),
if ((data['song'] ?? '') != '') Text(data['song']),
])),
Positioned(right: 12, bottom: 30, child: Column(children: [
IconButton(icon: const Icon(Icons.favorite, size: 38), onPressed: () => widget.doc.reference.update({'likes': FieldValue.increment(1)})),
Text('${data['likes'] ?? 0}'),
IconButton(icon: const Icon(Icons.comment, size: 38), onPressed: showComments),
const Text('تعليق'),
IconButton(icon: const Icon(Icons.share, size: 38), onPressed: sharePost),
const Text('مشاركة'),
IconButton(icon: Icon(downloading ? Icons.hourglass_top : Icons.download, size: 38), onPressed: downloadPost),
const Text('تنزيل'),
])),
]);
}
}

class SearchPage extends StatefulWidget {
const SearchPage({super.key});
@override
State<SearchPage> createState() => _SearchPageState();
}
class _SearchPageState extends State<SearchPage> {
String q = '';
@override
Widget build(BuildContext context) => SafeArea(child: Column(children: [
Padding(padding: const EdgeInsets.all(16), child: TextField(onChanged: (v) => setState(() => q = v.trim()), decoration: const InputDecoration(hintText: 'ابحث عن فيديو أو صورة...', prefixIcon: Icon(Icons.search), border: OutlineInputBorder()))),
Expanded(child: StreamBuilder<QuerySnapshot>(
stream: FirebaseFirestore.instance.collection('posts').snapshots(),
builder: (c, s) {
if (!s.hasData) return const Center(child: CircularProgressIndicator());
final docs = s.data!.docs.where((d) => q.isEmpty || (d['caption'] ?? '').toString().contains(q)).toList();
return GridView.builder(gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3), itemCount: docs.length, itemBuilder: (c, i) => docs[i]['type'] == 'image' ? Image.network(docs[i]['url'], fit: BoxFit.cover) : Container(color: Colors.pink, child: const Icon(Icons.play_arrow, size: 40)));
},
)),
]));
}

class UploadPage extends StatefulWidget {
const UploadPage({super.key});
@override
State<UploadPage> createState() => _UploadPageState();
}
class _UploadPageState extends State<UploadPage> {
File? file;
String type = 'video';
String song = '';
int filter = 0;
bool loading = false;
final caption = TextEditingController();
final songs = ['', 'أغنية ليبية 1', 'أغنية ليبية 2', 'موسيقى ترند 1', 'موسيقى ترند 2'];
final filters = [Colors.transparent, Colors.orange, Colors.blue, Colors.pink, Colors.green];

Future<void> pick() async {
final picked = await ImagePicker().pickMedia();
if (picked == null) return;
setState(() { file = File(picked.path); type = picked.path.toLowerCase().endsWith('.mp4') ? 'video' : 'image'; });
}

Future<String> uploadToImageKit(File f) async {
final name = ' ${DateTime.now().millisecondsSinceEpoch}_${f.path.split('/').last}';
final boundary = '----Dexter${DateTime.now().millisecondsSinceEpoch}';
final bytes = await f.readAsBytes();
final client = HttpClient();
final req = await client.postUrl(Uri.parse('https://upload.imagekit.io/api/v1/files/upload'));
req.headers.set(HttpHeaders.authorizationHeader, 'Basic ${base64Encode(utf8.encode('$imageKitPrivateKey:'))}');
req.headers.set(HttpHeaders.contentTypeHeader, 'multipart/form-data; boundary=$boundary');
void field(String n, String v) {
req.write('--$boundary\r\nContent-Disposition: form-data; name="$n"\r\n\r\n$v\r\n');
}
field('fileName', name);
field('publicKey', imageKitPublicKey);
field('useUniqueFileName', 'true');
req.write('--$boundary\r\nContent-Disposition: form-data; name="file"; filename="$name"\r\nContent-Type: application/octet-stream\r\n\r\n');
req.add(bytes);
req.write('\r\n--$boundary--\r\n');
final res = await req.close();
final body = await res.transform(utf8.decoder).join();
client.close();
if (res.statusCode != 200) throw Exception(body);
final data = jsonDecode(body) as Map<String, dynamic>;
return data['url'] as String;
}

Future<void> publish() async {
if (file == null) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اختر فيديو أو صورة قبل'))); return; }
setState(() => loading = true);
try {
final url = await uploadToImageKit(file!);
await FirebaseFirestore.instance.collection('posts').add({'url': url, 'type': type, 'caption': caption.text.trim(), 'user': '@bwmkhtr8096', 'likes': 0, 'song': song, 'filter': filter, 'time': FieldValue.serverTimestamp()});
if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم النشر')));
setState(() { file = null; caption.clear(); });
} catch (e) {
if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
}
setState(() => loading = false);
}

@override
Widget build(BuildContext context) => SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(children: [
const Text('رفع جديد', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
const SizedBox(height: 16),
GestureDetector(onTap: pick, child: Container(height: 260, width: double.infinity, color: Colors.grey[850], child: file == null ? const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.video_library, size: 70), Text('اضغط اختيار فيديو أو صورة من تلفونك')]) : type == 'image' ? ColorFiltered(colorFilter: ColorFilter.mode(filters[filter].withOpacity(0.35), BlendMode.overlay), child: Image.file(file!, fit: BoxFit.cover)) : const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.check_circle, size: 70, color: Colors.green), Text('تم اختيار الفيديو')]))),
if (type == 'image' && file != null) Row(mainAxisAlignment: MainAxisAlignment.center, children: [
const Text('تعديل الصورة: '),
for (int i = 0; i < filters.length; i++) GestureDetector(onTap: () => setState(() => filter = i), child: Container(margin: const EdgeInsets.all(4), width: 34, height: 34, decoration: BoxDecoration(color: i == 0 ? Colors.white : filters[i], shape: BoxShape.circle, border: Border.all(color: filter == i ? Colors.yellow : Colors.grey)))),
]),
const SizedBox(height: 12),
DropdownButtonFormField<String>(value: song, decoration: const InputDecoration(labelText: 'اختر أغنية', border: OutlineInputBorder()), items: songs.map((s) => DropdownMenuItem(value: s, child: Text(s.isEmpty ? 'بدون أغنية' : s))).toList(), onChanged: (v) => setState(() => song = v ?? '')),
const SizedBox(height: 12),
TextField(controller: caption, decoration: const InputDecoration(hintText: 'اكتب وصف الفيديو...', border: OutlineInputBorder())),
const SizedBox(height: 16),
ElevatedButton(onPressed: loading ? null : publish, child: Text(loading ? 'قاعد ينشر...' : 'نشر الفيديو')),
])));
}

class MessagesPage extends StatelessWidget {
const MessagesPage({super.key});
@override
Widget build(BuildContext context) => const Center(child: Text('الرسائل'));
}

class ProfilePage extends StatelessWidget {
const ProfilePage({super.key});
@override
Widget build(BuildContext context) => SafeArea(child: Column(children: [
const SizedBox(height: 30),
const CircleAvatar(radius: 45, child: Icon(Icons.person, size: 50)),
const SizedBox(height: 10),
const Text('@bwmkhtr8096', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
const SizedBox(height: 20),
Expanded(child: StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('posts').where('user', isEqualTo: '@bwmkhtr8096').snapshots(), builder: (c, s) => !s.hasData ? const Center(child: CircularProgressIndicator()) : GridView.builder(gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3), itemCount: s.data!.docs.length, itemBuilder: (c, i) => s.data!.docs[i]['type'] == 'image' ? Image.network(s.data!.docs[i]['url'], fit: BoxFit.cover) : Container(color: Colors.pink, child: const Icon(Icons.play_arrow, size: 40))))),
]));
}
