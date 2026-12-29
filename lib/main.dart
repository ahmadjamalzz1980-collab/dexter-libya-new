import 'package:flutter/material.dart';

void main() {
  runApp(const DexterApp());
}

class DexterApp extends StatelessWidget {
  const DexterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selected = 0;
  final List<Color> colors = [
    Colors.deepPurple,
    Colors.teal,
    Colors.deepOrange,
    Colors.indigo,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            scrollDirection: Axis.vertical,
            itemCount: colors.length,
            itemBuilder: (context, index) {
              return Container(
                color: colors[index],
                child: Center(
                  child: Text(
                    'فيديو ${index + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          ),
          const Positioned(
            top: 50,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                'DEXTER LIBYA',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Positioned(
            right: 15,
            bottom: 100,
            child: Column(
              children: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.favorite, color: Colors.white, size: 40),
                ),
                const Text('0', style: TextStyle(color: Colors.white)),
                const SizedBox(height: 20),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.comment, color: Colors.white, size: 40),
                ),
                const Text('0', style: TextStyle(color: Colors.white)),
                const SizedBox(height: 20),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.share, color: Colors.white, size: 40),
                ),
                const Text('مشاركة', style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
          const Positioned(
            left: 15,
            bottom: 90,
            child: Text(
              '@dexter_libya\nمرحبا بيك في دكستر ليبيا',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        currentIndex: selected,
        onTap: (i) {
          setState(() {
            selected = i;
          });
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