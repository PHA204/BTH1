import 'package:flutter/material.dart';
import 'package:noidung1/model/Recipe.dart';
import 'package:noidung1/screen/RecipeDetailScreen.dart';
class RecipeItem extends StatelessWidget {
  final Recipe recipe;

  const RecipeItem({required this.recipe});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(8),
      child: ListTile(
        leading: Image.network(
          recipe.imageUrl,
          width: 60,
          height: 60,
          fit: BoxFit.cover,
        ),
        title: Text(recipe.name),
        subtitle: Text(recipe.shortDescription),
        trailing: Icon(Icons.arrow_forward_ios),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RecipeDetailScreen(recipe: recipe),
            ),
          );
        },
      ),
    );
  }
}