// ---------------------------------------------------------------------------
// App-wide constants
// ---------------------------------------------------------------------------
// Replace SPOONACULAR_API_KEY with your key from https://spoonacular.com/food-api
// Replace AMAZON_ASSOCIATE_TAG with your Associates tag from
//   https://affiliate-program.amazon.com/
// ---------------------------------------------------------------------------

class AppConstants {
  AppConstants._();

  // ── API ──────────────────────────────────────────────────────────────────
  static const String spoonacularBaseUrl =
      'https://api.spoonacular.com';
  static const String spoonacularApiKey =
      'YOUR_SPOONACULAR_API_KEY'; // ← swap this

  static const String amazonAssociateTag =
      'YOUR_AMAZON_TAG-20'; // ← swap this

  // ── Firestore collections ─────────────────────────────────────────────────
  static const String usersCollection = 'users';
  static const String pantryCollection = 'pantry';
  static const String favoritesCollection = 'favorites';

  // ── Recipe search thresholds ──────────────────────────────────────────────
  /// Maximum missing ingredients to still show a recipe as "almost there"
  static const int maxMissingIngredients = 3;

  // ── Sorting options ───────────────────────────────────────────────────────
  static const List<String> recipeSortOptions = [
    'Relevance',
    'Rating',
    'Time',
    'Missing ingredients',
  ];

  // ── Common ingredient categories & ingredients ────────────────────────────
  static const Map<String, List<String>> commonIngredients = {
    'Dairy & Eggs': [
      'Eggs',
      'Milk',
      'Butter',
      'Cheddar cheese',
      'Mozzarella',
      'Parmesan',
      'Heavy cream',
      'Sour cream',
      'Greek yogurt',
      'Cream cheese',
    ],
    'Proteins': [
      'Chicken breast',
      'Ground beef',
      'Salmon',
      'Tuna (canned)',
      'Bacon',
      'Shrimp',
      'Tofu',
      'Chickpeas',
      'Black beans',
      'Lentils',
    ],
    'Vegetables': [
      'Garlic',
      'Onion',
      'Tomato',
      'Spinach',
      'Broccoli',
      'Carrot',
      'Celery',
      'Bell pepper',
      'Zucchini',
      'Mushrooms',
      'Potato',
      'Sweet potato',
      'Corn',
      'Cucumber',
      'Lettuce',
    ],
    'Fruits': [
      'Lemon',
      'Lime',
      'Banana',
      'Apple',
      'Avocado',
      'Strawberries',
      'Blueberries',
      'Mango',
      'Orange',
    ],
    'Grains & Pasta': [
      'All-purpose flour',
      'Rice',
      'Pasta',
      'Bread',
      'Oats',
      'Quinoa',
      'Tortillas',
      'Panko breadcrumbs',
    ],
    'Pantry Staples': [
      'Olive oil',
      'Vegetable oil',
      'Soy sauce',
      'Honey',
      'Sugar',
      'Brown sugar',
      'Baking powder',
      'Baking soda',
      'Vinegar',
      'Chicken broth',
      'Vegetable broth',
      'Tomato paste',
      'Crushed tomatoes',
      'Coconut milk',
    ],
    'Herbs & Spices': [
      'Salt',
      'Black pepper',
      'Cumin',
      'Paprika',
      'Chili powder',
      'Garlic powder',
      'Onion powder',
      'Oregano',
      'Basil',
      'Thyme',
      'Rosemary',
      'Cinnamon',
      'Cayenne',
      'Turmeric',
      'Ginger',
    ],
    'Condiments': [
      'Ketchup',
      'Mayonnaise',
      'Mustard',
      'Hot sauce',
      'Worcestershire sauce',
      'Fish sauce',
      'Sesame oil',
      'Sriracha',
    ],
  };
}
