import 'package:flutter/material.dart';
import 'package:noidung1/screen/RecipeListScreen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Công thức Nấu ăn',
      theme: ThemeData(
        primarySwatch: Colors.orange,
      ),
      home: RecipeListScreen(),
    );
  }
}