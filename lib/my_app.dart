import 'package:flutter/material.dart';
import 'package:studentapp/students.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student Info',
      home: Students(),
    );
  }
}
