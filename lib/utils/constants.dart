class AppConstants {
  // App Info
  static const String appName = 'Find';
  static const String appVersion = '1.0.0';

  // Categories
  static const List<String> categories = [
    'Restaurant',
    'Terrain',
    'Toilette',
    'Parking',
    'Autres',
  ];

  static const Map<String, String> categoryIcons = {
    'Restaurant': '🍔',
    'Terrain': '⚽',
    'Toilette': '🚻',
    'Parking': '🅿️',
    'Autres': '📍',
  };

  // Firestore Collections
  static const String usersCollection = 'users';
  static const String locationsCollection = 'locations';
  static const String categoriesCollection = 'categories';
  static const String reviewsCollection = 'reviews';

  // Validation
  static const int minPasswordLength = 6;
  static const int maxNameLength = 100;
  static const int maxDescriptionLength = 500;

  // Pagination
  static const int pageSize = 20;

  // Map
  static const double defaultMapZoom = 15.0;
  static const double initialMapZoom = 12.0;
}
