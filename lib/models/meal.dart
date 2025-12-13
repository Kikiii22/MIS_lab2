class Meal {
  String idMeal;
  String strMeal;
  String strMealThumb;
  String? strInstructions;
  List<String>? ingredients;
  String? strYoutube;
  String? strCategory;
  bool isFavorite;

  Meal({
    required this.idMeal,
    required this.strMeal,
    required this.strMealThumb,
    this.strCategory,
    this.strInstructions,
    this.ingredients,
    this.strYoutube,
    this.isFavorite=false,
  });

  Meal.fromJson(Map<String, dynamic> json)
    : idMeal = json['idMeal'] ?? '',
      strMeal = json['strMeal'] ?? '',
      strMealThumb = json['strMealThumb'] ?? '',
      strCategory = null,
      strInstructions = null,
      ingredients = null,
      strYoutube = null,
      isFavorite=false;


  factory Meal.fromDetailJson(Map<String, dynamic> json) {
    List<String> list = [];
    for (int i = 1; i <= 20; i++) {
      final ingredient = json['strIngredient$i'];
      final measure = json['strMeasure$i'];
      if (ingredient != null &&
          ingredient.toString().trim().isNotEmpty &&
          ingredient.toString().toLowerCase() != 'null') {
        final measureText =
            (measure != null &&
                measure.toString().trim().isNotEmpty &&
                measure.toString().toLowerCase() != 'null')
            ? measure.toString().trim()
            : '';
        list.add(
          measureText.isEmpty
              ? ingredient.toString().trim()
              : '$measureText ${ingredient.toString().trim()}',
        );
      }
    }
    return Meal(
      idMeal: json['idMeal'] ?? '',
      strMeal: json['strMeal'] ?? '',
      strMealThumb: json['strMealThumb'] ?? '',
      strCategory: json['strCategory'],
      strInstructions: json['strInstructions'],
      ingredients: list,
      strYoutube: json['strYoutube'],
      isFavorite: false,
    );
  }
}
