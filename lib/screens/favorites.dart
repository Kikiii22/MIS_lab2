import 'package:flutter/material.dart';
import '../models/favs.dart';
import '../models/meal.dart';
import '../widgets/card_meal.dart';

class FavoritesScreen extends StatefulWidget {
  final Function(Meal)? onRemoveFavorite;

  const FavoritesScreen({super.key, this.onRemoveFavorite});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  Widget build(BuildContext context) {
    final favoriteRecipes = Favorites.favoriteMeals;

    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: favoriteRecipes.isEmpty
          ? const Center(child: Text('No favorites yet!'))
          : GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 3 / 4,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: favoriteRecipes.length,
        itemBuilder: (context, index) {
          final meal = favoriteRecipes[index];
          return GestureDetector(
            onTap: () {},
            child: MealCard(
              meal: meal,
              onFavoriteToggle: () {
                setState(() {
                  widget.onRemoveFavorite?.call(meal);
                });
              },
            ),
          );
        },
      ),
    );
  }
}
