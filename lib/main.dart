import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Count Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF7C3AED), useMaterial3: true, fontFamily: 'Poppins'),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int totalCount = 0;
  static const String countPrefs = "count";
  static const String datePrefs = "date";

  @override
  void initState() {
    super.initState();
    getCount();
  }

  Future<void> saveCount() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(countPrefs, totalCount);
    await prefs.setString(datePrefs, DateTime.now().toString());
  }

  Future<void> getCount() async {
    final prefs = await SharedPreferences.getInstance();
    DateTime date = DateTime.parse(prefs.getString(datePrefs) ?? DateTime.now().toString());
    if (DateTime.now().day != date.day) {
      await prefs.setInt(countPrefs, 0);
      await prefs.setString(datePrefs, DateTime.now().toString());
    }

    setState(() {
      totalCount = prefs.getInt(countPrefs) ?? 0;
    });
  }

  Future<void> resetCount() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(countPrefs, 0);
    setState(() {
      totalCount = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text("Count Tracker", style: TextStyle(fontWeight: FontWeight.w600)),
        elevation: 0,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          children: [
            // Top count card
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFB3E5FC), Color(0xFFE1BEE7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 10, offset: const Offset(0, 4))],
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                      onPressed: resetCount,
                      icon: const Icon(Icons.restart_alt, color: Colors.black54),
                      tooltip: 'Reset count',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "$totalCount",
                    style: const TextStyle(fontSize: 64, fontWeight: FontWeight.bold, color: Color(0xFF4A148C)),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Today's Count",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.black54),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // Add count circles
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Add Count",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF4A148C)),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 90,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 4,
                itemBuilder: (context, index) => buildCircleButton(index + 1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildCircleButton(int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(50),
        onTap: () {
          showDialog(context: context, builder: (context) => dialogWidget(index));
        },
        child: Container(
          height: 70,
          width: 70,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 6, offset: const Offset(0, 3))],
          ),
          child: Center(
            child: Text(
              "$index",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0D47A1)),
            ),
          ),
        ),
      ),
    );
  }

  Widget dialogWidget(int index) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.add_circle_outline, color: Color(0xFF4A148C), size: 48),
            const SizedBox(height: 16),
            const Text("Add this count?", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(
              "Are you sure you want to add $index to your total?",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C3AED),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    setState(() {
                      totalCount += index;
                      saveCount();
                    });
                    Navigator.pop(context);
                  },
                  child: const Text("Add"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
