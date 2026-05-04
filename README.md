# Find App - Découverte de Lieux Communautaire

Une application mobile Flutter permettant aux utilisateurs de découvrir et partager des lieux (restaurants, terrains, toilettes, etc.) dans leur communauté.

## 🎯 Fonctionnalités

- **Authentification**: Inscription et connexion sécurisée avec Firebase
- **Découverte de lieux**: Recherche et filtrage des lieux par catégorie
- **Ajouter des lieux**: Les utilisateurs connectés peuvent ajouter de nouveaux lieux avec adresse
- **Profil utilisateur**: Gestion du profil et des thèmes personnalisés
- **Système de communauté**: Contributions basées sur la communauté

## 🛠️ Stack Technologique

- **Framework**: Flutter (Dart)
- **Backend**: Firebase (Firestore, Authentication, Storage)
- **Gestion d'état**: Riverpod
- **Navigation**: GoRouter
- **Localisation**: Geolocator + Google Maps

## 📦 Installation

### Prérequis
- Flutter 3.0+
- Dart 3.0+
- Firebase CLI
- Android Studio / Xcode

### Étapes d'installation

1. **Cloner le projet**
```bash
git clone <repository>
cd find_app
```

2. **Installer les dépendances**
```bash
flutter pub get
```

3. **Configuration Firebase**
```bash
# Installer Firebase CLI
npm install -g firebase-tools

# Authentification
firebase login

# Initialiser Firebase
flutterfire configure
```

4. **Lancer l'application**
```bash
flutter run
```

## 📁 Structure du Projet

```
lib/
├── main.dart                    # Point d'entrée
├── firebase_options.dart        # Configuration Firebase (généré)
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── home/
│   │   └── home_screen.dart
│   ├── discover/
│   │   └── discover_screen.dart
│   ├── add_location/
│   │   └── add_location_screen.dart
│   └── profile/
│       └── profile_screen.dart
├── models/
│   ├── location_model.dart
│   ├── user_model.dart
│   └── category_model.dart
├── services/
│   ├── firebase_service.dart
│   ├── location_service.dart
│   └── auth_service.dart
├── providers/
│   ├── auth_provider.dart
│   ├── location_provider.dart
│   └── theme_provider.dart
├── widgets/
│   ├── location_card.dart
│   ├── category_filter.dart
│   └── custom_app_bar.dart
└── utils/
    ├── constants.dart
    ├── app_colors.dart
    └── validators.dart
```

## 🔐 Configuration Firebase

### Firestore Collections

#### `users`
```json
{
  "id": "user_id",
  "email": "user@example.com",
  "fullName": "Nom Complet",
  "avatar": "url_avatar",
  "theme": "light|dark",
  "createdAt": "timestamp",
  "bio": "Biographie"
}
```

#### `locations`
```json
{
  "id": "location_id",
  "name": "Nom du lieu",
  "category": "restaurant|terrain|toilet|other",
  "address": "123 Rue Example, Ville",
  "latitude": 48.8566,
  "longitude": 2.3522,
  "description": "Description du lieu",
  "rating": 4.5,
  "reviews": [],
  "addedBy": "user_id",
  "createdAt": "timestamp",
  "updatedAt": "timestamp",
  "images": ["url1", "url2"]
}
```

#### `categories`
```json
{
  "id": "category_id",
  "name": "Restaurant|Terrain|Toilette|Parking|Etc",
  "icon": "url_icon",
  "color": "#FF5733"
}
```

## 🎨 Thèmes

L'application supporte les thèmes clair et sombre, avec personnalisation pour les utilisateurs connectés.

## 👥 Contribution

Les contributions sont bienvenues! Veuillez créer une branche pour vos changements et soumettre une pull request.

## 📄 License

Ce projet est sous license MIT.

## 📞 Support

Pour toute question ou support, veuillez créer une issue sur GitHub.
