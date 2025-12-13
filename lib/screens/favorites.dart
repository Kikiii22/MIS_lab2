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
  final Color _mainPink = const Color(0xFFFF6F91);
  final Color _lightPink = const Color(0xFFFFC1CC);
  final Color _bgPink = const Color(0xFFFFEEF4);

  @override
  Widget build(BuildContext context) {
    final favoriteRecipes = Favorites.favoriteMeals;

    return Scaffold(
      backgroundColor: _bgPink,
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [_mainPink, _lightPink],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Text(
          'Favorites',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: favoriteRecipes.isEmpty
          ? const Center(
        child: Text('No favorites yet!'),
      )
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
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: _lightPink,
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
                child: MealCard(
                  meal: meal,
                  onFavoriteToggle: () {
                    setState(() {
                      widget.onRemoveFavorite?.call(meal);
                    });
                  },
                ),
            ),
          );
        },
      ),
    );
  }
}
