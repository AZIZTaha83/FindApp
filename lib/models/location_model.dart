import 'package:cloud_firestore/cloud_firestore.dart';

class LocationModel {
  final String id;
  final String name;
  final String category;
  final String address;
  final double latitude;
  final double longitude;
  final String description;
  final double rating;
  final String addedBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String>? images;
  final int reviewCount;

  LocationModel({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.description,
    this.rating = 0.0,
    required this.addedBy,
    required this.createdAt,
    required this.updatedAt,
    this.images,
    this.reviewCount = 0,
  });

  factory LocationModel.fromMap(Map<String, dynamic> data, String docId) {
    return LocationModel(
      id: docId,
      name: data['name'] ?? '',
      category: data['category'] ?? '',
      address: data['address'] ?? '',
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0.0,
      description: data['description'] ?? '',
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      addedBy: data['addedBy'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      images: List<String>.from(data['images'] ?? []),
      reviewCount: data['reviewCount'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'description': description,
      'rating': rating,
      'addedBy': addedBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'images': images ?? [],
      'reviewCount': reviewCount,
    };
  }

  LocationModel copyWith({
    String? id,
    String? name,
    String? category,
    String? address,
    double? latitude,
    double? longitude,
    String? description,
    double? rating,
    String? addedBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? images,
    int? reviewCount,
  }) {
    return LocationModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      description: description ?? this.description,
      rating: rating ?? this.rating,
      addedBy: addedBy ?? this.addedBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      images: images ?? this.images,
      reviewCount: reviewCount ?? this.reviewCount,
    );
  }
}
