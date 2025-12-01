import 'package:flutter/material.dart';
import 'package:noidung1/model/Recipe.dart';

class RecipeDetailScreen extends StatelessWidget {
  final Recipe recipe;

  const RecipeDetailScreen({required this.recipe});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.name),
        backgroundColor: Colors.orange,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hình ảnh lớn
            Image.network(
              recipe.imageUrl,
              width: double.infinity,
              height: 250,
              fit: BoxFit.cover,
            ),
            
            // Tiêu đề
            Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                recipe.name,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            
            // Nguyên liệu
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Nguyên liệu:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            ...recipe.ingredients.map((ingredient) => Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text('• $ingredient'),
            )),
            
            SizedBox(height: 16),
            
            // Các bước thực hiện
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Các bước thực hiện:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            ...recipe.steps.asMap().entries.map((entry) => Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text('${entry.key + 1}. ${entry.value}'),
            )),
            
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}