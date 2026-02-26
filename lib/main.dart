import 'package:flutter/material.dart';
import 'package:vsmt_app/com/connection_manager.dart';
import 'package:vsmt_app/view/pages/main_page.dart';

void initModules() {
  ConnectionManager();
}

void main() {
  initModules();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        cardColor: Color.fromARGB(255, 134, 134, 134),
        textTheme: TextTheme(
          titleLarge: TextStyle(
            fontSize: 32,
            color: Color.fromARGB(255, 255, 255, 255),
          ),
          titleSmall: TextStyle(
            fontSize: 16,
            color: Color.fromARGB(255, 255, 255, 255),
          ),
          displayMedium: TextStyle(
            fontSize: 22,
            color: Color.fromARGB(255, 255, 255, 255),
          ),
          displaySmall: TextStyle(
            fontSize: 22,
            color: Color.fromARGB(255, 255, 255, 255),
          ),
          bodyMedium: TextStyle(
            fontSize: 12,
            color: Color.fromARGB(255, 255, 255, 255),
          ),
        ),
      ),
      home: MainPage(),
    );
  }
}
