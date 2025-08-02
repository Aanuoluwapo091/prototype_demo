import 'package:flutter/material.dart';
import 'package:prototype_demo/login.dart';
import 'package:prototype_demo/puzzle.dart';

void main() {
  runApp(LanguageApp());
}

class LanguageApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Language App',
      theme: ThemeData(primarySwatch: Colors.blue),
      debugShowCheckedModeBanner: false,
      home: AnimatedMemoryGame(),
    );
  }
}
