import 'package:flutter/material.dart';
import 'ui/screens/teacher_dashboard.dart';

void main() {
  runApp(const BridgeAiApp());
}

class BridgeAiApp extends StatelessWidget {
  const BridgeAiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bridge AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const TeacherDashboard(), 
    );
  }
}