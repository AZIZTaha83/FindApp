/// Configuration pour les services externes
class ExternalServicesConfig {
  /// Clé API Google Places
  /// À générer depuis: https://console.cloud.google.com/
  /// Activer l'API: Places API, Maps API
  static const String googlePlacesApiKey = 'AIzaSyCX1NfeYPHxhin9-q1-ew81mi_wlcb6bL8';

  /// Rayon de recherche par défaut en mètres
  static const int defaultSearchRadiusMeters = 5000; // 5 km

  /// Nombre maximum de résultats pour les recherches
  static const int maxSearchResults = 20;

  /// Tutoriel: Comment obtenir une clé API Google
  /// 1. Aller sur https://console.cloud.google.com/
  /// 2. Créer un nouveau projet
  /// 3. Activer les APIs: "Places API" et "Maps API"
  /// 4. Créer une clé API (Identifiants > Créer des identifiants > Clé API)
  /// 5. Ajouter des restrictions (optionnel mais recommandé)
  /// 6. Remplacer 'YOUR_GOOGLE_PLACES_API_KEY' par votre clé
  ///
  /// Attention: Ne pas commiter la clé API dans Git!
  /// Ajouter "lib/config/external_services_config.dart" dans .gitignore
}
