import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:find_app/providers/google_places_provider.dart';
import 'package:find_app/services/google_places_service.dart';
import 'package:find_app/utils/app_colors.dart';

class GooglePlacesSearchWidget extends ConsumerStatefulWidget {
  final Function(PlaceDetails) onPlaceSelected;
  final String? initialValue;
  final String hintText;

  const GooglePlacesSearchWidget({
    super.key,
    required this.onPlaceSelected,
    this.initialValue,
    this.hintText = 'Rechercher une adresse...',
  });

  @override
  ConsumerState<GooglePlacesSearchWidget> createState() =>
      _GooglePlacesSearchWidgetState();
}

class _GooglePlacesSearchWidgetState
    extends ConsumerState<GooglePlacesSearchWidget> {
  late TextEditingController _controller;
  bool _showSuggestions = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final searchResults =
        ref.watch(searchPlacesProvider(_controller.text));

    return Column(
      children: [
        // Search field
        TextField(
          controller: _controller,
          decoration: InputDecoration(
            hintText: widget.hintText,
            prefixIcon: const Icon(Icons.location_on),
            suffixIcon: _controller.text.isNotEmpty
                ? GestureDetector(
                    onTap: () {
                      setState(() {
                        _controller.clear();
                        _showSuggestions = false;
                      });
                    },
                    child: const Icon(Icons.clear),
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onChanged: (value) {
            setState(() {
              _showSuggestions = value.isNotEmpty;
            });
          },
          onTap: () {
            setState(() {
              _showSuggestions = _controller.text.isNotEmpty;
            });
          },
        ),
        // Suggestions list
        if (_showSuggestions)
          searchResults.when(
            loading: () => Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1A1F2E) : Colors.white,
                border: Border.all(
                  color: isDark ? const Color(0xFF334155) : AppColors.border,
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
              ),
              child: const SizedBox(
                height: 40,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            error: (error, stackTrace) => Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1A1F2E) : Colors.white,
                border: Border.all(
                  color: isDark ? const Color(0xFF334155) : AppColors.border,
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
              ),
              child: Text(
                'Erreur: ${error.toString()}',
                style: TextStyle(
                  color: AppColors.error,
                  fontSize: 14,
                ),
              ),
            ),
            data: (predictions) {
              if (predictions.isEmpty) {
                return Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1A1F2E) : Colors.white,
                    border: Border.all(
                      color:
                          isDark ? const Color(0xFF334155) : AppColors.border,
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(8),
                      bottomRight: Radius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Aucun résultat',
                    style: TextStyle(
                      color: isDark ? Colors.grey : Colors.grey[600],
                    ),
                  ),
                );
              }

              return Container(
                margin: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1A1F2E) : Colors.white,
                  border: Border.all(
                    color: isDark ? const Color(0xFF334155) : AppColors.border,
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(8),
                    bottomRight: Radius.circular(8),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: predictions.length,
                  itemBuilder: (context, index) {
                    final prediction = predictions[index];
                    return GestureDetector(
                      onTap: () async {
                        // Charger les détails du lieu sélectionné
                        try {
                          final service = ref.read(googlePlacesServiceProvider);
                          final details = await service.getPlaceDetails(
                            placeId: prediction.placeId,
                          );
                          widget.onPlaceSelected(details);
                          setState(() {
                            _controller.text = details.address;
                            _showSuggestions = false;
                          });
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Erreur: ${e.toString()}'),
                              backgroundColor: AppColors.error,
                            ),
                          );
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              prediction.mainText,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            if (prediction.secondaryText.isNotEmpty)
                              Text(
                                prediction.secondaryText,
                                style: TextStyle(
                                  color: isDark ? Colors.grey : Colors.grey[600],
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
      ],
    );
  }
}
