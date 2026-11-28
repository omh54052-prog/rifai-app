import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';

const green = Color(0xFF3F5A2A);
const gold = Color(0xFFC9A24B);
final darkMode = ValueNotifier<bool>(false);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final p = await SharedPreferences.getInstance();
  darkMode.value = p.getBool('dark') ?? false;
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: darkMode,
      builder: (_, dark, __) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'الطريقة الرفاعية',
        locale: const Locale('ar'),
        builder: (c, w) => Directionality(textDirection: TextDirection.rtl, child: w!),
        theme: ThemeData(
          brightness: dark ? Brightness.dark : Brightness.light,
          scaffoldBackgroundColor: dark ? const Color(0xFF14200E) : Colors.white,
          colorScheme: ColorScheme.fromSeed(
              seedColor: green, brightness: dark ? Brightness.dark : Brightness.light),
          appBarTheme: const AppBarTheme(backgroundColor: green, foregroundColor: Colors.white),
        ),
        home: const Home(),
      ),
    );
  }
}

class PatternPainter extends CustomPainter {
  final Color color;
  PatternPainter(this.color);
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const cell = 56.0;
    for (double x = 0; x < s.width + cell; x += cell) {
      for (double y = 0; y < s.height + cell; y += cell) {
        final c = Offset(x, y);
        for (final a in [0.0, pi / 4]) {
          final path = Path();
          for (int i = 0; i < 4; i++) {
            final ang = a + i * pi / 2 + pi / 4;
            final pt = c + Offset(cos(ang), sin(ang)) * (cell * 0.45);
            i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
          }
          path.close();
          canvas.drawPath(path, p);
        }
      }
    }
  }
  @override
  bool shouldRepaint(_) => false;
}

class Item {
  final String title;
  final IconData icon;
  final Widget Function() page;
  Item(this.title, this.icon, this.page);
}

class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext context) {
    Widget soon(String t) => Soon(t);
    final items = [
      Item('السبحة', Icons.radio_button_checked, () => const Tasbih()),
      Item('التعريف بالطريق', Icons.info_outline, () => soon('التعريف بالطريق')),
      Item('الأوراد الخاصة', Icons.alarm, () => soon('الأوراد الخاصة')),
      Item('أوراد الطريقة الرفاعية', Icons.menu_book, () => soon('أوراد الطريقة الرفاعية')),
      Item('الكتب المقروءة على الشيخ', Icons.library_books, () => soon('الكتب المقروءة على الشيخ')),
      Item('الدروس', Icons.play_circle_outline, () => soon('الدروس')),
      Item('الورد العام', Icons.article_outlined, () => soon('الورد العام')),
      Item('المصحف للقراءة', Icons.auto_stories, () => soon('المصحف للقراءة')),
      Item('المصحف للسماع', Icons.headphones, () => soon('المصحف للسماع')),
      Item('بطاقات المريدين', Icons.badge_outlined, () => soon('بطاقات المريدين')),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('الطريقة الرفاعية'),
        centerTitle: true,
        bottom: PreferredSize(
            preferredSize: const Size.fromHeight(3),
            child: Container(height: 3, color: gold)),
        actions: [
          IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => const Settings())))
        ],
      ),
      body: Stack(children: [
        Positioned.fill(
            child: CustomPaint(painter: PatternPainter(gold.withOpacity(0.18)))),
        GridView.count(
          padding: const EdgeInsets.all(16),
          crossAxisCount: 2,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          children: items
              .map((i) => InkWell(
                    onTap: () => Navigator.push(
                        context, MaterialPageRoute(builder: (_) => i.page())),
                    child: Container(
                      decoration: BoxDecoration(
                        color: green,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: gold, width: 2),
                      ),
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(i.icon, size: 40, color: gold),
                            const SizedBox(height: 10),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Text(i.title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ]),
                    ),
                  ))
              .toList(),
        ),
      ]),
    );
  }
}

class Soon extends StatelessWidget {
  final String t;
  const Soon(this.t, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(t)),
      body: const Center(child: Text('قيد البناء...')));
}

class Tasbih extends StatefulWidget {
  const Tasbih({super.key});
  @override
  State<Tasbih> createState() => _TasbihState();
}

class _TasbihState extends State<Tasbih> {
  int count = 0;
  SharedPreferences? prefs;
  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      prefs = p;
      setState(() => count = p.getInt('tasbih') ?? 0);
    });
  }

  Future<void> tap() async {
    setState(() => count++);
    prefs?.setInt('tasbih', count);
    if (count % 100 == 0 && (await Vibration.hasVibrator() ?? false)) {
      Vibration.vibrate(duration: 500);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('السبحة'), actions: [
        IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => count = 0);
              prefs?.setInt('tasbih', 0);
            })
      ]),
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('${count % 100} / 100',
              style: const TextStyle(fontSize: 22, color: gold)),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: tap,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: green,
                  border: Border.all(color: gold, width: 4)),
              alignment: Alignment.center,
              child: Text('$count',
                  style: const TextStyle(
                      fontSize: 60, color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 24),
          Text('الدورات الكاملة: ${count ~/ 100}'),
        ]),
      ),
    );
  }
}

class Settings extends StatelessWidget {
  const Settings({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('الإعدادات')),
        body: ValueListenableBuilder<bool>(
          valueListenable: darkMode,
          builder: (_, d, __) => SwitchListTile(
            title: const Text('الوضع الليلي'),
            value: d,
            onChanged: (v) async {
              darkMode.value = v;
              (await SharedPreferences.getInstance()).setBool('dark', v);
            },
          ),
        ),
      );
}
