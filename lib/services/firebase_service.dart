import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:find_app/models/user_model.dart';
import 'package:find_app/utils/constants.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create user document
  Future<void> createUserDocument({
    required String uid,
    required String email,
    required String fullName,
  }) async {
    try {
      await _firestore.collection(AppConstants.usersCollection).doc(uid).set({
        'email': email,
        'fullName': fullName,
        'theme': 'light',
        'createdAt': FieldValue.serverTimestamp(),
        'favoriteLocations': [],
      });
    } catch (e) {
      throw Exception('Erreur lors de la création du profil: $e');
    }
  }

  // Get user document
  Future<UserModel?> getUserDocument({required String uid}) async {
    try {
      final doc = await _firestore.collection(AppConstants.usersCollection).doc(uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() ?? {}, doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Erreur lors de la récupération du profil: $e');
    }
  }

  // Update user document
  Future<void> updateUserDocument({
    required String uid,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _firestore.collection(AppConstants.usersCollection).doc(uid).update(data);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour du profil: $e');
    }
  }

  // Update user theme
  Future<void> updateUserTheme({
    required String uid,
    required String theme,
  }) async {
    try {
      await _firestore.collection(AppConstants.usersCollection).doc(uid).update({
        'theme': theme,
      });
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour du thème: $e');
    }
  }

  // Add favorite location
  Future<void> addFavoriteLocation({
    required String uid,
    required String locationId,
  }) async {
    try {
      await _firestore.collection(AppConstants.usersCollection).doc(uid).update({
        'favoriteLocations': FieldValue.arrayUnion([locationId]),
      });
    } catch (e) {
      throw Exception('Erreur lors de l\'ajout aux favoris: $e');
    }
  }

  // Remove favorite location
  Future<void> removeFavoriteLocation({
    required String uid,
    required String locationId,
  }) async {
    try {
      await _firestore.collection(AppConstants.usersCollection).doc(uid).update({
        'favoriteLocations': FieldValue.arrayRemove([locationId]),
      });
    } catch (e) {
      throw Exception('Erreur lors de la suppression des favoris: $e');
    }
  }

  // Stream user favorites
  Stream<List<String>> getUserFavoritesStream({required String uid}) {
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .snapshots()
        .map((doc) => List<String>.from(doc.data()?['favoriteLocations'] ?? []));
  }
}
