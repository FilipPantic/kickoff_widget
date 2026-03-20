// lib/main.dart
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'screens/home_page.dart'; 

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kickoff Widget',
      // Tamna tema sa crvenim akcentima
      theme: ThemeData.dark().copyWith(
        primaryColor: const Color(0xFFDC052D),
        scaffoldBackgroundColor: const Color(0xFF121212),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFDC052D),
          elevation: 0,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          iconTheme: IconThemeData(color: Colors.white),
        ),
        cardColor: const Color(0xFF1E1E1E),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: Color(0xFFDC052D),
        ),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: Color(0xFFDC052D),
        ),
      ),
      home: const HomePage(),
    );
  }
}