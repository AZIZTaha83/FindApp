import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:find_app/models/search_result_model.dart';
import 'package:find_app/models/review_model.dart';
import 'package:find_app/utils/app_colors.dart';
import 'package:find_app/widgets/reviews_section.dart';
import 'package:find_app/widgets/chat_section.dart';
import 'package:find_app/services/review_chat_service.dart';

class LocationDetailScreen extends StatefulWidget {
  final SearchResult result;

  const LocationDetailScreen({
    super.key,
    required this.result,
  });

  @override
  State<LocationDetailScreen> createState() => _LocationDetailScreenState();
}

class _LocationDetailScreenState extends State<LocationDetailScreen> {
  final _reviewChatService = ReviewChatService();
  final _firebaseAuth = FirebaseAuth.instance;
  
  late TextEditingController _reviewCommentController;
  late TextEditingController _chatMessageController;
  
  double _selectedRating = 5;
  List<ReviewModel> reviews = [];
  List<ChatMessageModel> messages = [];

  @override
  void initState() {
    super.initState();
    _reviewCommentController = TextEditingController();
    _chatMessageController = TextEditingController();
    _loadInitialData();
  }

  @override
  void dispose() {
    _reviewCommentController.dispose();
    _chatMessageController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    // Charger les avis et messages initiaux
    final loadedReviews = await _reviewChatService.getReviews(
      widget.result.details.name,
    );
    final loadedMessages = await _reviewChatService.getMessages(
      widget.result.details.name,
    );

    if (mounted) {
      setState(() {
        reviews = loadedReviews;
        messages = loadedMessages;
      });
    }
  }

  Future<void> _addReview() async {
    final currentUser = _firebaseAuth.currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vous devez être connecté pour ajouter un avis'),
        ),
      );
      return;
    }

    if (_reviewCommentController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Le commentaire ne peut pas être vide')),
      );
      return;
    }

    try {
      await _reviewChatService.addReview(
        locationId: widget.result.details.name,
        userId: currentUser.uid,
        userName: currentUser.displayName ?? 'Utilisateur',
        userAvatar: currentUser.photoURL ?? '',
        rating: _selectedRating,
        comment: _reviewCommentController.text,
      );

      if (mounted) {
        _reviewCommentController.clear();
        setState(() => _selectedRating = 5);
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Avis publié avec succès')),
        );

        // Recharger les avis
        _loadInitialData();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  Future<void> _sendMessage() async {
    final currentUser = _firebaseAuth.currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vous devez être connecté pour envoyer un message'),
        ),
      );
      return;
    }

    if (_chatMessageController.text.isEmpty) {
      return;
    }

    try {
      await _reviewChatService.sendMessage(
        locationId: widget.result.details.name,
        userId: currentUser.uid,
        userName: currentUser.displayName ?? 'Utilisateur',
        userAvatar: currentUser.photoURL ?? '',
        message: _chatMessageController.text,
      );

      if (mounted) {
        _chatMessageController.clear();

        // Recharger les messages
        _loadInitialData();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF000000) : Colors.white,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Image en haut
            SliverAppBar(
              expandedHeight: 250,
              pinned: true,
              backgroundColor: isDark ? const Color(0xFF000000) : Colors.white,
              flexibleSpace: FlexibleSpaceBar(
                background: widget.result.details.photoUrls.isNotEmpty
                    ? Image.network(
                        widget.result.details.photoUrls[0],
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: isDark ? const Color(0xFF1A1F2E) : Colors.grey[200],
                            child: Icon(
                              Icons.location_on,
                              size: 64,
                              color: isDark ? Colors.grey : Colors.grey[400],
                            ),
                          );
                        },
                      )
                    : Container(
                        color: isDark ? const Color(0xFF1A1F2E) : Colors.grey[200],
                        child: Icon(
                          Icons.location_on,
                          size: 64,
                          color: isDark ? Colors.grey : Colors.grey[400],
                        ),
                      ),
              ),
              leading: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.arrow_back, color: Colors.white),
                ),
              ),
            ),

            // Contenu principal
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nom
                    Text(
                      widget.result.details.name,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Adresse
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.location_on,
                          color: AppColors.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.result.details.address,
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Distance
                    if (widget.result.distanceFromUser > 0)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Row(
                          children: [
                            Icon(
                              Icons.straighten,
                              color: AppColors.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${widget.result.distanceFromUser.toStringAsFixed(2)} km',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Rating
                    if (widget.result.details.rating > 0)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Row(
                          children: [
                            Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${widget.result.details.rating} / 5.0',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 16),
                    Divider(
                      color: isDark ? const Color(0xFF334155) : Colors.grey[300],
                    ),
                    const SizedBox(height: 16),

                    // Téléphone
                    if (widget.result.details.phoneNumber.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Row(
                          children: [
                            Icon(
                              Icons.phone,
                              color: AppColors.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                widget.result.details.phoneNumber,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Site web
                    if (widget.result.details.website.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Row(
                          children: [
                            Icon(
                              Icons.language,
                              color: AppColors.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                widget.result.details.website,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.primary,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Statut ouverture
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: (widget.result.details.isOpen ?? false)
                            ? Colors.green.withOpacity(0.2)
                            : Colors.red.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: (widget.result.details.isOpen ?? false)
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                      child: Text(
                        (widget.result.details.isOpen ?? false) ? 'Ouvert' : 'Fermé',
                        style: TextStyle(
                          color:
                              (widget.result.details.isOpen ?? false)
                                  ? Colors.green
                                  : Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Avis Section
            SliverToBoxAdapter(
              child: ReviewsSection(
                locationId: widget.result.details.name,
                reviews: reviews,
                commentController: _reviewCommentController,
                selectedRating: _selectedRating,
                onRatingChanged: (rating) {
                  setState(() => _selectedRating = rating);
                },
                onAddReview: _addReview,
              ),
            ),

            // Chat Section
            SliverToBoxAdapter(
              child: ChatSection(
                locationId: widget.result.details.name,
                messages: messages,
                messageController: _chatMessageController,
                onSendMessage: _sendMessage,
              ),
            ),

            // Bottom padding
            const SliverPadding(
              padding: EdgeInsets.only(bottom: 24),
            ),
          ],
        ),
      ),
    );
  }
}
