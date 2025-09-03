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
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int totalCount = 0;
  static const String countPrefs = "count";

  @override
  void initState() {
    super.initState();
    getCount();
  }

  Future<void> saveCount() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt(countPrefs, totalCount);
  }

  Future<void> getCount() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      totalCount = prefs.getInt(countPrefs) ?? 0;
    });
  }

  Future<void> resetCount() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt(countPrefs, 0);
    setState(() {
      totalCount = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Count Tracker")),
      body: Center(
        child: Column(
          spacing: 50,
          children: [
            Container(
              height: 350,
              padding: EdgeInsets.all(16),
              width: double.infinity,
              color: const Color.fromARGB(255, 250, 236, 252),
              child: Column(
                spacing: 12,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          resetCount();
                        },
                        child: Text("Reset"),
                      ),
                    ],
                  ),
                  SizedBox(height: 30),
                  Text(
                    "$totalCount",
                    style: TextStyle(
                      fontSize: 50,
                      fontWeight: FontWeight.bold,
                      color: const Color.fromARGB(255, 113, 1, 38),
                    ),
                  ),
                  Text("Todays Count: ", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w400)),
                ],
              ),
            ),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemBuilder: (context, index) => buildContainer(index + 1),
                itemCount: 4,
                shrinkWrap: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildContainer(int index) {
    return InkWell(
      onTap: () {
        showDialog(context: context, builder: (context) => dialogWidget(index));
      },
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: Container(
          height: 60,
          width: 60,
          decoration: BoxDecoration(shape: BoxShape.circle, color: const Color.fromARGB(255, 221, 240, 255)),
          child: Center(
            child: Text(
              (index).toString(),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: const Color.fromARGB(255, 0, 69, 126)),
            ),
          ),
        ),
      ),
    );
  }

  Widget dialogWidget(int index) {
    return Dialog(
      child: Padding(
        padding: EdgeInsets.only(top: 32, left: 32, right: 32, bottom: 24),

        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  "Are you sure you want to\nadd count?",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: Colors.blueGrey),
                ),
              ],
            ),
            SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text("No", style: TextStyle(color: const Color.fromARGB(255, 8, 80, 139), fontSize: 20)),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      totalCount = totalCount + index;
                      saveCount();
                    });
                    Navigator.pop(context);
                  },
                  child: Text("Yes", style: TextStyle(color: const Color.fromARGB(255, 8, 80, 139), fontSize: 20)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
