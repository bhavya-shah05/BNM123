
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {

  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      debugShowCheckedModeBanner: true,

      title: 'FLICK',

      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF242327),
      ),

      home: const FlickHomePage(),
    );
  }
}

class FlickHomePage extends StatefulWidget {

  const FlickHomePage({super.key});

  @override
  State<FlickHomePage> createState() => _FlickHomePageState();
}