import 'package:flutter/material.dart';
import 'screens/category_list_screen.dart';
import 'screens/meal_list_screen.dart';
import 'screens/meal_details_screen.dart';
import 'screens/random_meal.dart';

void main() {
  runApp(const MealRecipesApp());
}

class MealRecipesApp extends StatelessWidget {
  const MealRecipesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meal App',
      theme: ThemeData(primarySwatch: Colors.pink),
      initialRoute: '/',
      routes: {
        '/': (context) => const CategoriesScreen(),
        MealsScreen.routeName: (context) => const MealsScreen(),
        MealDetailScreen.routeName: (context) => const MealDetailScreen(),
      },
    );
  }
}
