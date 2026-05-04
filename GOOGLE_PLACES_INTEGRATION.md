# Intégration Google Places API

## Vue d'ensemble
Cette intégration permet de récupérer automatiquement les adresses et images des lieux depuis Google Places API.

## Fonctionnalités

### 1. **Recherche d'adresses (Autocomplete)**
- Recherche en temps réel pendant la saisie
- Suggestions d'adresses avec lieu secondaire
- Récupération automatique des coordonnées (latitude, longitude)

### 2. **Récupération d'images**
- Téléchargement automatique des photos des lieux
- Support de plusieurs photos par lieu
- Génération d'URL avec optimisation de taille

### 3. **Lieux proches (Nearby Search)**
- Recherche de lieux à proximité des coordonnées
- Filtrage par type de lieu
- Récupération des détails (rating, téléphone, site web, horaires)

### 4. **Géocodage inverse**
- Conversion de coordonnées en adresse

## Installation

### Étape 1: Créer une clé API Google
1. Aller sur [Google Cloud Console](https://console.cloud.google.com/)
2. Créer un nouveau projet
3. Activer les APIs:
   - **Places API**
   - **Maps API** (pour les images et détails)
4. Créer une clé API:
   - Aller à "Identifiants"
   - Cliquer sur "Créer des identifiants" → "Clé API"
5. Ajouter des restrictions (recommandé):
   - Application restrictions: Android/iOS
   - Restrictions d'API: Limiter aux APIs ci-dessus

### Étape 2: Ajouter la clé API
Remplacer `YOUR_GOOGLE_PLACES_API_KEY` dans ce fichier:
```dart
// lib/config/external_services_config.dart
static const String googlePlacesApiKey = 'YOUR_GOOGLE_PLACES_API_KEY';
```

### Étape 3: Ajouter la clé API aux configurations natives

#### Android
```xml
<!-- android/app/src/main/AndroidManifest.xml -->
<application>
    <meta-data
        android:name="com.google.android.geo.API_KEY"
        android:value="YOUR_GOOGLE_PLACES_API_KEY" />
</application>
```

#### iOS
```swift
// ios/Runner/GeneratedPluginRegistrant.swift
// Ou dans Info.plist:
<key>GoogleMapsApiKey</key>
<string>YOUR_GOOGLE_PLACES_API_KEY</string>
```

### Étape 4: Installer les dépendances
```bash
flutter pub get
```

## Utilisation

### 1. **Widget de recherche d'adresses**
```dart
import 'package:find_app/widgets/google_places_search_widget.dart';

GooglePlacesSearchWidget(
  onPlaceSelected: (PlaceDetails details) {
    print('Nom: ${details.name}');
    print('Adresse: ${details.address}');
    print('Latitude: ${details.latitude}');
    print('Longitude: ${details.longitude}');
    print('Photos: ${details.photoUrls}');
    print('Rating: ${details.rating}');
  },
  hintText: 'Rechercher une adresse...',
)
```

### 2. **Service direct**
```dart
import 'package:find_app/services/google_places_service.dart';

final service = GooglePlacesService();

// Rechercher des lieux
final predictions = await service.searchPlaces(input: 'Paris');

// Récupérer les détails
final details = await service.getPlaceDetails(placeId: 'ChIJ...');

// Lieux proches
final nearby = await service.getNearbyPlaces(
  latitude: 48.8566,
  longitude: 2.3522,
  radiusMeters: 5000,
  type: 'restaurant',
);

// Géocodage inverse
final address = await service.reverseGeocode(
  latitude: 48.8566,
  longitude: 2.3522,
);
```

### 3. **Avec Riverpod (Provider)**
```dart
// Recherche
final results = ref.watch(searchPlacesProvider('Paris'));

// Détails
final details = ref.watch(placeDetailsProvider('ChIJ...'));

// Lieux proches
final nearby = ref.watch(nearbyPlacesProvider((
  latitude: 48.8566,
  longitude: 2.3522,
  radiusMeters: 5000,
)));

// Géocodage inverse
final address = ref.watch(reverseGeocodeProvider((
  latitude: 48.8566,
  longitude: 2.3522,
)));
```

## Modèles de données

### PlaceDetails
```dart
class PlaceDetails {
  final String name;                // Nom du lieu
  final String address;             // Adresse complète
  final double latitude;            // Latitude
  final double longitude;           // Longitude
  final String phoneNumber;         // Numéro de téléphone
  final String website;             // Site web
  final List<String> photoUrls;     // URLs des photos
  final double rating;              // Note (0-5)
  final List<String> types;         // Types (restaurant, hôtel, etc.)
  final bool? isOpen;               // Ouvert ou fermé
}
```

### PlacePrediction
```dart
class PlacePrediction {
  final String placeId;             // ID unique du lieu
  final String mainText;            // Texte principal
  final String secondaryText;       // Texte secondaire
  final String description;         // Description complète
}
```

### NearbyPlace
```dart
class NearbyPlace {
  final String placeId;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final List<String> types;
  final String? photoUrl;           // URL d'une photo
  final double rating;
  final bool? isOpen;
}
```

## Récupérer les images

### URL directe d'une photo
```dart
final photoUrl = service.getPhotoUrl(
  photoReference: 'photo_reference_from_api',
  maxWidth: 600,
);
```

### Utiliser avec Image Widget
```dart
Image.network(
  photoUrl,
  fit: BoxFit.cover,
  errorBuilder: (context, error, stackTrace) {
    return Container(
      color: Colors.grey,
      child: Icon(Icons.image_not_supported),
    );
  },
)
```

## Données récupérables

Chaque détail de lieu contient:
- ✅ **Nom** du lieu
- ✅ **Adresse complète**
- ✅ **Coordonnées GPS** (latitude, longitude)
- ✅ **Photos** (URLs directes)
- ✅ **Rating** (note de 0-5)
- ✅ **Nombre d'avis**
- ✅ **Téléphone**
- ✅ **Site web**
- ✅ **Horaires d'ouverture**
- ✅ **Type** (restaurant, hôtel, etc.)

## Limites et tarification

### Limites gratuites (Google Places API):
- 25,000 appels gratuits par jour
- Après: $7 USD par 1,000 appels (Nearby Search)
- Après: $7 USD par 1,000 appels (Details)

### Conseils d'optimisation:
1. **Cache les résultats** dans Firestore
2. **Limite les recherches** (ne pas faire 1 requête par caractère)
3. **Utilise les sessions tokens** pour grouper les requêtes
4. **Stocke les photoUrls** plutôt que de les télécharger

## Exemple d'intégration complète

```dart
// Dans add_location_screen.dart
final service = ref.read(googlePlacesServiceProvider);

// 1. Rechercher l'adresse
final predictions = await service.searchPlaces(input: addressInput);

// 2. Utiliser la sélection
final details = await service.getPlaceDetails(placeId: selectedPrediction.placeId);

// 3. Ajouter le lieu
final location = LocationModel(
  name: details.name,
  address: details.address,
  latitude: details.latitude,
  longitude: details.longitude,
  images: details.photoUrls,
  rating: details.rating,
  // ...
);

await locationService.addLocation(location: location);
```

## Dépannage

### "API Key Error"
- Vérifier que la clé API est correcte
- Vérifier que l'API est activée dans Google Cloud Console

### "Zero results"
- L'adresse n'existe pas en France (vérifier les restrictions)
- La requête est trop restrictive

### Images ne s'affichent pas
- Les URLs sont correctes mais nécessitent internet
- Vérifier les permissions de réseau

### Rate limit exceeded
- Trop de requêtes (réduire la fréquence)
- Mettre à jour le plan de tarification

## Sécurité

⚠️ **IMPORTANT**: 
- Ne pas commiter la clé API en clair
- Utiliser des variables d'environnement
- Ajouter à `.gitignore`:
  ```
  lib/config/external_services_config.dart
  ```
- Utiliser un fichier `.env` ou secrets manager

## Support

Pour plus d'informations:
- [Documentation Google Places API](https://developers.google.com/maps/documentation/places/web-service/overview)
- [Console Google Cloud](https://console.cloud.google.com)
