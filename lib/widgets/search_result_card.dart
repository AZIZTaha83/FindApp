import 'package:flutter/material.dart';
import 'package:find_app/models/search_result_model.dart';
import 'package:find_app/widgets/image_carousel_widget.dart';
import 'package:find_app/utils/app_colors.dart';

class SearchResultCard extends StatelessWidget {
  final SearchResult result;
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteTap;

  const SearchResultCard({
    super.key,
    required this.result,
    this.onTap,
    this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Carousel d'images (carré)
              if (result.images.isNotEmpty)
                AspectRatio(
                  aspectRatio: 1,
                  child: ImageCarouselWidget(
                    imageUrls: result.images,
                    title: '',
                  ),
                ),
              if (result.images.isEmpty)
                AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    color: isDark ? const Color(0xFF1A1F2E) : Colors.grey[300],
                    child: Icon(
                      Icons.location_on,
                      size: 48,
                      color: isDark ? Colors.grey : Colors.grey[600],
                    ),
                  ),
                ),
              // Détails au bas
              Container(
                color: isDark ? const Color(0xFF1A1F2E) : Colors.white,
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nom de l'établissement
                    Text(
                      result.displayName,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    // Adresse
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 12,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            result.displayAddress,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Rating et distance
                    Row(
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.star,
                              size: 12,
                              color: Color(0xFFFDB022),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              result.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 12),
                        if (result.distanceFromUser > 0)
                          Row(
                            children: [
                              Icon(
                                Icons.directions,
                                size: 12,
                                color: Colors.grey[600],
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '${result.distanceFromUser.toStringAsFixed(1)} km',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
