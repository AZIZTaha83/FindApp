import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String email;
  final String fullName;
  final String? avatar;
  final String theme; // 'light' or 'dark'
  final DateTime createdAt;
  final String? bio;
  final List<String>? favoriteLocations;

  UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    this.avatar,
    this.theme = 'light',
    required this.createdAt,
    this.bio,
    this.favoriteLocations,
  });

  factory UserModel.fromMap(Map<String, dynamic> data, String docId) {
    return UserModel(
      id: docId,
      email: data['email'] ?? '',
      fullName: data['fullName'] ?? '',
      avatar: data['avatar'],
      theme: data['theme'] ?? 'light',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      bio: data['bio'],
      favoriteLocations: List<String>.from(data['favoriteLocations'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'fullName': fullName,
      'avatar': avatar,
      'theme': theme,
      'createdAt': Timestamp.fromDate(createdAt),
      'bio': bio,
      'favoriteLocations': favoriteLocations ?? [],
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? fullName,
    String? avatar,
    String? theme,
    DateTime? createdAt,
    String? bio,
    List<String>? favoriteLocations,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      avatar: avatar ?? this.avatar,
      theme: theme ?? this.theme,
      createdAt: createdAt ?? this.createdAt,
      bio: bio ?? this.bio,
      favoriteLocations: favoriteLocations ?? this.favoriteLocations,
    );
  }
}
