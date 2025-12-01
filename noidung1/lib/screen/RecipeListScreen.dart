import 'package:flutter/material.dart';
import 'package:noidung1/model/Recipe.dart';
import 'package:noidung1/widget/StatelessWidget.dart';

class RecipeListScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Công thức Nấu ăn'),
        backgroundColor: Colors.orange,
      ),
      body: ListView.builder(
        itemCount: recipes.length,
        itemBuilder: (context, index) {
          return RecipeItem(recipe: recipes[index]);
        },
      ),
    );
  }
}