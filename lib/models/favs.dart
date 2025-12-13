import '../models/meal.dart';

class Favorites {
  static final List<Meal> favoriteMeals = [];
  static void add(Meal meal) {
    if (!favoriteMeals.any((m) => m.idMeal == meal.idMeal)) {
      favoriteMeals.add(meal);
    }
  }

  static void remove(Meal meal) {
    favoriteMeals.removeWhere((m) => m.idMeal == meal.idMeal);
  }
}
