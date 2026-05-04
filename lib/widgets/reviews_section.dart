import 'package:flutter/material.dart';
import 'package:find_app/models/review_model.dart';
import 'package:find_app/utils/app_colors.dart';

class ReviewsSection extends StatefulWidget {
  final String locationId;
  final List<ReviewModel> reviews;
  final TextEditingController commentController;
  final double selectedRating;
  final Function(double) onRatingChanged;
  final VoidCallback onAddReview;

  const ReviewsSection({
    super.key,
    required this.locationId,
    required this.reviews,
    required this.commentController,
    required this.selectedRating,
    required this.onRatingChanged,
    required this.onAddReview,
  });

  @override
  State<ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends State<ReviewsSection> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final avgRating = widget.reviews.isNotEmpty
        ? widget.reviews.map((r) => r.rating).reduce((a, b) => a + b) /
            widget.reviews.length
        : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header avec stats
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Avis (${widget.reviews.length})',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (widget.reviews.isNotEmpty)
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          size: 16,
                          color: Colors.amber,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${avgRating.toStringAsFixed(1)} / 5.0',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              TextButton.icon(
                onPressed: () {
                  setState(() => _isExpanded = !_isExpanded);
                },
                icon: Icon(
                  _isExpanded ? Icons.expand_less : Icons.add,
                  color: AppColors.primary,
                ),
                label: Text(
                  _isExpanded ? 'Annuler' : 'Ajouter',
                  style: TextStyle(color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),

        // Formulaire ajouter avis (expandable)
        if (_isExpanded)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A1F2E) : Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? const Color(0xFF334155) : Colors.grey[300]!,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Rating selector
                Text(
                  'Votre note',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: List.generate(
                    5,
                    (index) => GestureDetector(
                      onTap: () {
                        widget.onRatingChanged((index + 1).toDouble());
                      },
                      child: Icon(
                        Icons.star,
                        size: 28,
                        color: index < widget.selectedRating
                            ? Colors.amber
                            : (isDark ? const Color(0xFF334155) : Colors.grey[300]!),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Comment input
                TextField(
                  controller: widget.commentController,
                  maxLines: 3,
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Partagez votre expérience...',
                    hintStyle: TextStyle(
                      color: isDark ? Colors.grey[600] : Colors.grey[400],
                    ),
                    filled: true,
                    fillColor:
                        isDark ? const Color(0xFF0F1419) : Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: isDark
                            ? const Color(0xFF334155)
                            : Colors.grey[300]!,
                      ),
                    ),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                ),
                const SizedBox(height: 12),

                // Submit button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: widget.onAddReview,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                    ),
                    child: const Text('Publier l\'avis'),
                  ),
                ),
              ],
            ),
          ),

        const SizedBox(height: 16),
        Divider(
          color: isDark ? const Color(0xFF334155) : Colors.grey[300],
        ),

        // Liste des avis
        if (widget.reviews.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'Aucun avis pour le moment',
                style: TextStyle(
                  color: isDark ? Colors.grey[600] : Colors.grey[400],
                ),
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.reviews.length,
            separatorBuilder: (context, index) => Divider(
              color: isDark ? const Color(0xFF334155) : Colors.grey[300],
              height: 1,
            ),
            itemBuilder: (context, index) {
              final review = widget.reviews[index];
              return _ReviewItem(review: review, isDark: isDark);
            },
          ),
      ],
    );
  }
}

class _ReviewItem extends StatelessWidget {
  final ReviewModel review;
  final bool isDark;

  const _ReviewItem({
    required this.review,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundImage: review.userAvatar.isNotEmpty
                          ? NetworkImage(review.userAvatar)
                          : null,
                      child: review.userAvatar.isEmpty
                          ? Icon(
                              Icons.person,
                              size: 12,
                              color: AppColors.primary,
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            review.userName,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          Text(
                            _formatDate(review.createdAt),
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark
                                  ? Colors.grey[600]
                                  : Colors.grey[400],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: List.generate(
                  5,
                  (index) => Icon(
                    Icons.star,
                    size: 14,
                    color: index < review.rating.toInt()
                        ? Colors.amber
                        : (isDark ? const Color(0xFF334155) : Colors.grey[300]!),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Commentaire
          Text(
            review.comment,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.grey[300] : Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),

          // Like button
          Row(
            children: [
              Icon(
                Icons.thumb_up_outlined,
                size: 14,
                color: AppColors.primary,
              ),
              const SizedBox(width: 4),
              Text(
                '${review.likes}',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return 'À l\'instant';
      }
      return 'Il y a ${difference.inHours}h';
    } else if (difference.inDays < 7) {
      return 'Il y a ${difference.inDays}j';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
