import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:find_app/models/review_model.dart';

class ReviewChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ===== REVIEWS =====

  /// Ajouter un nouvel avis
  Future<void> addReview({
    required String locationId,
    required String userId,
    required String userName,
    required String userAvatar,
    required double rating,
    required String comment,
  }) async {
    try {
      await _firestore
          .collection('locations')
          .doc(locationId)
          .collection('reviews')
          .add({
        'userId': userId,
        'userName': userName,
        'userAvatar': userAvatar,
        'rating': rating,
        'comment': comment,
        'createdAt': FieldValue.serverTimestamp(),
        'likes': 0,
      });
    } catch (e) {
      throw Exception('Erreur lors de l\'ajout de l\'avis: $e');
    }
  }

  /// Récupérer tous les avis d'un lieu
  Future<List<ReviewModel>> getReviews(String locationId) async {
    try {
      final snapshot = await _firestore
          .collection('locations')
          .doc(locationId)
          .collection('reviews')
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => ReviewModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      print('Erreur lors de la récupération des avis: $e');
      return [];
    }
  }

  /// Stream en temps réel des avis
  Stream<List<ReviewModel>> getReviewsStream(String locationId) {
    return _firestore
        .collection('locations')
        .doc(locationId)
        .collection('reviews')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ReviewModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  /// Liker/Unlike un avis
  Future<void> toggleLikeReview({
    required String locationId,
    required String reviewId,
    required bool isLiked,
  }) async {
    try {
      final docRef = _firestore
          .collection('locations')
          .doc(locationId)
          .collection('reviews')
          .doc(reviewId);

      if (isLiked) {
        await docRef.update({
          'likes': FieldValue.increment(-1),
        });
      } else {
        await docRef.update({
          'likes': FieldValue.increment(1),
        });
      }
    } catch (e) {
      throw Exception('Erreur lors du changement du like: $e');
    }
  }

  /// Supprimer un avis
  Future<void> deleteReview({
    required String locationId,
    required String reviewId,
  }) async {
    try {
      await _firestore
          .collection('locations')
          .doc(locationId)
          .collection('reviews')
          .doc(reviewId)
          .delete();
    } catch (e) {
      throw Exception('Erreur lors de la suppression de l\'avis: $e');
    }
  }

  // ===== CHAT MESSAGES =====

  /// Envoyer un message de chat
  Future<void> sendMessage({
    required String locationId,
    required String userId,
    required String userName,
    required String userAvatar,
    required String message,
  }) async {
    try {
      await _firestore
          .collection('locations')
          .doc(locationId)
          .collection('chat')
          .add({
        'userId': userId,
        'userName': userName,
        'userAvatar': userAvatar,
        'message': message,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Erreur lors de l\'envoi du message: $e');
    }
  }

  /// Récupérer tous les messages d'un lieu
  Future<List<ChatMessageModel>> getMessages(String locationId) async {
    try {
      final snapshot = await _firestore
          .collection('locations')
          .doc(locationId)
          .collection('chat')
          .orderBy('createdAt', descending: false)
          .limit(50)
          .get();

      return snapshot.docs
          .map((doc) => ChatMessageModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      print('Erreur lors de la récupération des messages: $e');
      return [];
    }
  }

  /// Stream en temps réel des messages
  Stream<List<ChatMessageModel>> getMessagesStream(String locationId) {
    return _firestore
        .collection('locations')
        .doc(locationId)
        .collection('chat')
        .orderBy('createdAt', descending: false)
        .limit(50)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ChatMessageModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  /// Supprimer un message
  Future<void> deleteMessage({
    required String locationId,
    required String messageId,
  }) async {
    try {
      await _firestore
          .collection('locations')
          .doc(locationId)
          .collection('chat')
          .doc(messageId)
          .delete();
    } catch (e) {
      throw Exception('Erreur lors de la suppression du message: $e');
    }
  }
}
