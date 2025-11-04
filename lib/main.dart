import 'package:flutter/material.dart';
import 'package:workshop7_218/screen/formscreen.dart';
import 'package:workshop7_218/screen/display.dart'; // เพิ่ม import DisplayScreen

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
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
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: TabBarView(
          children: [
            const FormScreen(),       // Tab 1: ฟอร์มบันทึกคะแนน
            const DisplayScreen(),    // Tab 2: รายชื่อนักเรียน
          ],
        ),
        backgroundColor: const Color.fromARGB(255, 49, 224, 157),
        bottomNavigationBar: const TabBar(
          tabs: [
            Tab(text: "บันทึกคะแนน"),
            Tab(text: "รายชื่อนักเรียน"),
          ],
          labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
          labelColor: Color.fromARGB(225, 255, 255, 255),
        ),
      ),
    );
  }
}
