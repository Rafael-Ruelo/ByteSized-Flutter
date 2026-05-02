import 'package:flutter/material.dart';
import 'screens/upload_screen.dart';

void main() {
  runApp(const ByteSizedApp());
}

class ByteSizedApp extends StatelessWidget {
  const ByteSizedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ByteSized',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFF18181B),
      ),
      home: const UploadScreen(),
    );
  }
}
