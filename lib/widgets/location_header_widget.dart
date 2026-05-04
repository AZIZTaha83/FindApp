import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:find_app/services/location_service.dart';
import 'package:find_app/services/google_places_service.dart';
import 'package:find_app/utils/app_colors.dart';

class LocationHeaderWidget extends StatefulWidget {
  final Position? currentPosition;
  final Function(Position) onLocationChanged;

  const LocationHeaderWidget({
    super.key,
    required this.currentPosition,
    required this.onLocationChanged,
  });

  @override
  State<LocationHeaderWidget> createState() => _LocationHeaderWidgetState();
}

class _LocationHeaderWidgetState extends State<LocationHeaderWidget> {
  final LocationService _locationService = LocationService();
  final GooglePlacesService _googlePlacesService = GooglePlacesService();
  late TextEditingController _cityController;
  String _currentCity = '📍 Chargement...';
  bool _isLoading = true;
  List<dynamic> _suggestions = [];
  bool _showSuggestions = false;
  bool _loadingSuggestions = false;

  @override
  void initState() {
    super.initState();
    _cityController = TextEditingController();
    _cityController.addListener(_onCityChanged);
    _loadCity();
  }

  @override
  void didUpdateWidget(LocationHeaderWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Recharger la ville si la position change
    if (oldWidget.currentPosition != widget.currentPosition &&
        widget.currentPosition != null) {
      _loadCity();
    }
  }

  @override
  void dispose() {
    _cityController.removeListener(_onCityChanged);
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _onCityChanged() async {
    final query = _cityController.text.trim();

    if (query.isEmpty) {
      setState(() {
        _suggestions = [];
        _showSuggestions = false;
      });
      return;
    }

    if (query.length < 2) {
      return;
    }

    setState(() => _loadingSuggestions = true);

    try {
      final predictions =
          await _googlePlacesService.searchPlaces(input: query);

      if (mounted) {
        setState(() {
          _suggestions = predictions;
          _showSuggestions = predictions.isNotEmpty;
          _loadingSuggestions = false;
        });
      }
    } catch (e) {
      print('Erreur autocomplétion: $e');
      if (mounted) {
        setState(() {
          _loadingSuggestions = false;
        });
      }
    }
  }

  Future<void> _loadCity() async {
    if (widget.currentPosition == null) {
      if (mounted) {
        setState(() {
          _currentCity = '❌ Localisation non disponible';
          _isLoading = false;
        });
      }
      return;
    }

    if (mounted) {
      setState(() => _isLoading = true);
    }

    try {
      print(
          'Chargement ville pour: ${widget.currentPosition!.latitude}, ${widget.currentPosition!.longitude}');

      final city = await _locationService.getCityFromCoordinates(
        widget.currentPosition!.latitude,
        widget.currentPosition!.longitude,
      );

      print('Ville obtenue: $city');

      if (mounted) {
        setState(() {
          _currentCity = city;
          _cityController.text = city;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Erreur lors du chargement de la ville: $e');
      if (mounted) {
        setState(() {
          _currentCity = '⚠️ Ville non trouvée (Cliquez pour modifier)';
          _isLoading = false;
        });
      }
    }
  }

  void _showLocationPicker() {
    _cityController.clear();
    _suggestions.clear();
    _showSuggestions = false;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        title: const Text('Modifier la localisation'),
        content: SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Localisation actuelle: $_currentCity',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _cityController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Exemple: Paris, Lyon, Berlin...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.location_on),
                  suffixIcon: _loadingSuggestions
                      ? Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.primary,
                              ),
                            ),
                          ),
                        )
                      : null,
                ),
                onChanged: (value) {
                  _onCityChanged();
                },
                onSubmitted: (value) {
                  if (value.isNotEmpty) {
                    Navigator.pop(context);
                    _updateLocation(value);
                  }
                },
              ),
              const SizedBox(height: 12),
              // Liste de suggestions
              if (_showSuggestions && _suggestions.isNotEmpty)
                Flexible(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.grey[300]!,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _suggestions.length,
                      itemBuilder: (context, index) {
                        final suggestion = _suggestions[index];
                        final description = suggestion.description ?? '';

                        return ListTile(
                          leading: const Icon(
                            Icons.location_on_outlined,
                            size: 20,
                          ),
                          title: Text(
                            description.split(',').first,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13),
                          ),
                          subtitle: Text(
                            description.length > 30
                                ? '${description.substring(0, 30)}...'
                                : description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                          ),
                          onTap: () {
                            // Utiliser juste le premier mot (la ville)
                            final cityNameOnly =
                                description.split(',').first.trim();
                            _cityController.text = cityNameOnly;
                            setState(() {
                              _showSuggestions = false;
                              _suggestions = [];
                            });

                            Navigator.pop(context);
                            _updateLocation(cityNameOnly);
                          },
                          dense: true,
                        );
                      },
                    ),
                  ),
                )
              else if (_cityController.text.isNotEmpty &&
                  !_loadingSuggestions &&
                  _suggestions.isEmpty &&
                  _showSuggestions)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    'Aucune suggestion trouvée',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              final inputCity = _cityController.text.trim();

              if (inputCity.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Veuillez entrer une ville'),
                    backgroundColor: AppColors.error,
                  ),
                );
                return;
              }

              Navigator.pop(context);
              _updateLocation(inputCity);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
            child: const Text('Modifier'),
          ),
        ],
      ),
    );
  }

  Future<void> _updateLocation(String cityName) async {
    print('Recherche coordonnées pour: $cityName');

    // Afficher un loading
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🔍 Recherche en cours...'),
        duration: Duration(seconds: 2),
      ),
    );

    try {
      final position =
          await _locationService.getCoordinatesFromAddress(cityName);

      if (position != null && mounted) {
        print(
            'Position trouvée: ${position.latitude}, ${position.longitude}');

        widget.onLocationChanged(position);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Localisation mise à jour: $cityName'),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 2),
          ),
        );

        // Recharger la ville pour afficher le vrai nom
        _loadCity();
      } else {
        print('Aucune position trouvée pour: $cityName');

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  '❌ "$cityName" non trouvée.\nVérifiez l\'orthographe ou essayez une autre ville.'),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      print('Erreur lors de la recherche: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erreur: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      color: isDark ? const Color(0xFF0F1419) : Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ma localisation',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.grey[500] : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: _showLocationPicker,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color:
                    isDark ? const Color(0xFF1A1F2E) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF334155)
                      : Colors.grey.shade300,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_isLoading)
                          SizedBox(
                            height: 16,
                            width: 100,
                            child: LinearProgressIndicator(
                              minHeight: 2,
                              backgroundColor: Colors.grey.shade300,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.primary,
                              ),
                            ),
                          )
                        else
                          Text(
                            _currentCity,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: isDark ? Colors.grey[600] : Colors.grey[400],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
