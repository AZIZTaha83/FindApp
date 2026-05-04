class ReviewModel {
  final String id;
  final String userId;
  final String userName;
  final String userAvatar;
  final double rating;
  final String comment;
  final DateTime createdAt;
  final int likes;

  ReviewModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.likes = 0,
  });

  factory ReviewModel.fromMap(Map<String, dynamic> data, String docId) {
    return ReviewModel(
      id: docId,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? 'Utilisateur',
      userAvatar: data['userAvatar'] ?? '',
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      comment: data['comment'] ?? '',
      createdAt: (data['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
      likes: data['likes'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'userAvatar': userAvatar,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt,
      'likes': likes,
    };
  }
}

class ChatMessageModel {
  final String id;
  final String userId;
  final String userName;
  final String userAvatar;
  final String message;
  final DateTime createdAt;

  ChatMessageModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.message,
    required this.createdAt,
  });

  factory ChatMessageModel.fromMap(Map<String, dynamic> data, String docId) {
    return ChatMessageModel(
      id: docId,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? 'Utilisateur',
      userAvatar: data['userAvatar'] ?? '',
      message: data['message'] ?? '',
      createdAt: (data['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'userAvatar': userAvatar,
      'message': message,
      'createdAt': createdAt,
    };
  }
}
