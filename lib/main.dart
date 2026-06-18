import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const MoodMealApp());
}

class MoodMealApp extends StatelessWidget {
  const MoodMealApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MoodMeal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C3AED),
          brightness: Brightness.light,
          primary: const Color(0xFF7C3AED),
          secondary: const Color(0xFFFF4D9D),
          tertiary: const Color(0xFFFF8A3D),
          surface: const Color(0xFFFFFBFF),
          onSurface: const Color(0xFF241A2F),
        ),
        scaffoldBackgroundColor: const Color(0xFFFFFBFF),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
          backgroundColor: Color(0xFFFFFBFF),
          foregroundColor: Color(0xFF241A2F),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
