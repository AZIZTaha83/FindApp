# Find App - Flutter + Firebase

## Project Overview
Find est une application mobile de découverte de lieux communautaire basée sur Flutter et Firebase, permettant aux utilisateurs de:
- Découvrir des restaurants, terrains, toilettes et autres lieux
- Ajouter de nouveaux lieux avec adresses
- Basé sur la communauté
- Gestion des thèmes pour utilisateurs connectés

## Tech Stack
- **Frontend**: Flutter (Dart)
- **Backend**: Firebase (Firestore, Authentication, Storage)
- **Database**: Firestore
- **Authentication**: Firebase Auth

## Project Structure
```
find_app/
├── lib/
│   ├── main.dart                 # Point d'entrée
│   ├── firebase_options.dart     # Configuration Firebase
│   ├── screens/
│   │   ├── auth/                 # Authentification
│   │   ├── home/                 # Page d'accueil
│   │   ├── discover/             # Découverte des lieux
│   │   ├── add_location/         # Ajouter un lieu
│   │   └── profile/              # Profil utilisateur
│   ├── models/
│   │   ├── location_model.dart
│   │   ├── user_model.dart
│   │   └── category_model.dart
│   ├── services/
│   │   ├── firebase_service.dart
│   │   ├── location_service.dart
│   │   └── auth_service.dart
│   ├── providers/
│   │   ├── auth_provider.dart
│   │   ├── location_provider.dart
│   │   └── theme_provider.dart
│   ├── widgets/
│   │   ├── location_card.dart
│   │   ├── category_filter.dart
│   │   └── custom_app_bar.dart
│   └── utils/
│       ├── constants.dart
│       ├── app_colors.dart
│       └── validators.dart
├── pubspec.yaml
├── README.md
└── .gitignore
```

## Checklist du Projet

- [ ] Configuration Firebase
- [ ] Authentification utilisateur
- [ ] Modèles de données
- [ ] Services Firebase
- [ ] Pages principales (Home, Discover, Add Location, Profile)
- [ ] Gestion d'état avec Riverpod/GetX
- [ ] Système de thème
- [ ] Tests
- [ ] Documentation
