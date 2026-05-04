import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:find_app/providers/location_provider.dart';
import 'package:find_app/services/google_places_service.dart';
import 'package:find_app/models/search_result_model.dart';
import 'package:find_app/widgets/search_result_card.dart';
import 'package:find_app/widgets/location_header_widget.dart';
import 'package:find_app/screens/location_detail/location_detail_screen.dart';
import 'package:find_app/utils/app_colors.dart';
import 'package:geolocator/geolocator.dart';

class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  final GooglePlacesService _googlePlacesService = GooglePlacesService();
  final TextEditingController _searchController = TextEditingController();
  
  Map<String, List<SearchResult>> _themeResults = {};
  bool _isLoadingThemes = false;
  bool _showGoogleResults = false;
  String _searchQuery = '';
  List<SearchResult> _searchResults = [];
  Position? _currentPosition;

  final Map<String, String> themeTypes = {
    'Restaurants': 'restaurant',
    'Hôtels': 'hotel',
    'Toilettes': 'restroom',
    'Terrains': 'stadium',
    'Cafés': 'cafe',
    'Hôpitaux': 'hospital',
    'Magasins': 'shopping_mall',
    'Cinéma': 'movie_theater',
  };

  @override
  void initState() {
    super.initState();
    _requestLocationPermissionAndGetLocation();
  }

  Future<void> _requestLocationPermissionAndGetLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Permission de localisation refusée'),
              backgroundColor: AppColors.error,
            ),
          );
          return;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Permission de localisation désactivée. Allez dans les paramètres.'),
            backgroundColor: AppColors.error,
          ),
        );
        await Geolocator.openLocationSettings();
        return;
      }
      
      await _getCurrentLocation();
    } catch (e) {
      print('Erreur permission: $e');
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
      
      setState(() {
        _currentPosition = position;
      });
      
      // Charger tous les thèmes
      await _loadAllThemes();
    } catch (e) {
      print('Erreur localisation: $e');
    }
  }

  void _handleLocationChanged(Position newPosition) {
    setState(() {
      _currentPosition = newPosition;
    });
    _loadAllThemes();
  }

  Future<void> _loadAllThemes() async {
    if (_currentPosition == null) return;

    setState(() {
      _isLoadingThemes = true;
    });

    try {
      Map<String, List<SearchResult>> allResults = {};

      for (var entry in themeTypes.entries) {
        try {
          final nearbyPlaces = await _googlePlacesService.getNearbyPlaces(
            latitude: _currentPosition!.latitude,
            longitude: _currentPosition!.longitude,
            radiusMeters: 5000,
            type: entry.value,
          );

          List<SearchResult> results = [];
          for (var place in nearbyPlaces.take(10)) {
            try {
              final details = await _googlePlacesService.getPlaceDetails(
                placeId: place.placeId,
              );
              
              final distance = Geolocator.distanceBetween(
                _currentPosition!.latitude,
                _currentPosition!.longitude,
                details.latitude,
                details.longitude,
              ) / 1000;

              results.add(SearchResult(
                details: details,
                placeId: place.placeId,
                distanceFromUser: distance,
              ));
            } catch (e) {
              print('Erreur détails: $e');
            }
          }

          results.sort((a, b) => a.distanceFromUser.compareTo(b.distanceFromUser));
          allResults[entry.key] = results;
        } catch (e) {
          print('Erreur pour ${entry.key}: $e');
          allResults[entry.key] = [];
        }
      }

      setState(() {
        _themeResults = allResults;
        _isLoadingThemes = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingThemes = false;
      });
      print('Erreur chargement thèmes: $e');
    }
  }

  Future<void> _searchNearbyPlaces(String themeType) async {
    if (_currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Localisation non disponible'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _showGoogleResults = true;
    });

    try {
      final nearbyPlaces = await _googlePlacesService.getNearbyPlaces(
        latitude: _currentPosition!.latitude,
        longitude: _currentPosition!.longitude,
        radiusMeters: 5000,
        type: themeType,
      );

      List<SearchResult> results = [];
      for (var place in nearbyPlaces.take(10)) {
        try {
          final details = await _googlePlacesService.getPlaceDetails(
            placeId: place.placeId,
          );
          
          final distance = Geolocator.distanceBetween(
            _currentPosition!.latitude,
            _currentPosition!.longitude,
            details.latitude,
            details.longitude,
          ) / 1000;

          results.add(SearchResult(
            details: details,
            placeId: place.placeId,
            distanceFromUser: distance,
          ));
        } catch (e) {
          print('Erreur détails: $e');
        }
      }

      results.sort((a, b) => a.distanceFromUser.compareTo(b.distanceFromUser));

      setState(() {
        _searchResults = results;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _searchGooglePlaces(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _showGoogleResults = false;
      });
      return;
    }

    try {
      final predictions = await _googlePlacesService.searchPlaces(input: query);
      
      List<SearchResult> results = [];
      
      for (var prediction in predictions.take(5)) {
        try {
          final details = await _googlePlacesService.getPlaceDetails(
            placeId: prediction.placeId,
          );
          results.add(SearchResult(
            details: details,
            placeId: prediction.placeId,
          ));
        } catch (e) {
          print('Erreur: $e');
        }
      }

      setState(() {
        _searchResults = results;
        _showGoogleResults = true;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        // Contenu principal
        Scaffold(
          backgroundColor: isDark ? const Color(0xFF000000) : Colors.white,
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                // Location Header
                SliverToBoxAdapter(
                  child: LocationHeaderWidget(
                    currentPosition: _currentPosition,
                    onLocationChanged: _handleLocationChanged,
                  ),
                ),

                // Search bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1A1F2E) : const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                          fontSize: 16,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Commencer ma recherche',
                          hintStyle: TextStyle(
                            color: isDark ? const Color(0xFF9CA3AF) : Colors.grey,
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: isDark ? const Color(0xFF9CA3AF) : Colors.grey,
                          ),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? GestureDetector(
                                  onTap: () {
                                    _searchController.clear();
                                    setState(() {
                                      _searchResults = [];
                                      _showGoogleResults = false;
                                    });
                                  },
                                  child: Icon(
                                    Icons.clear,
                                    color: isDark ? const Color(0xFF9CA3AF) : Colors.grey,
                                  ),
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value;
                          });
                          _searchGooglePlaces(value);
                        },
                      ),
                    ),
                  ),
                ),

                // Résultats de recherche
                if (_showGoogleResults)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _showGoogleResults = false;
                                _searchResults = [];
                                _searchController.clear();
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF1A1F2E) : const Color(0xFFF5F5F5),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isDark ? const Color(0xFF334155) : AppColors.border,
                                ),
                              ),
                              child: Icon(
                                Icons.arrow_back,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              '${_searchResults.length} résultats trouvés',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                if (_showGoogleResults)
                  SliverFillRemaining(
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: _searchResults.length,
                      itemBuilder: (context, index) {
                        final result = _searchResults[index];
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    LocationDetailScreen(result: result),
                              ),
                            );
                          },
                          child: SearchResultCard(
                            result: result,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      LocationDetailScreen(result: result),
                                ),
                              );
                            },
                            onFavoriteTap: () {},
                          ),
                        );
                      },
                    ),
                  ),

                // Listes par thème (quand pas en recherche)
                if (!_showGoogleResults)
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final entries = themeTypes.entries.toList();
                        final entry = entries[index];
                        final isDark = Theme.of(context).brightness == Brightness.dark;

                        if (_themeResults[entry.key] == null ||
                            _themeResults[entry.key]!.isEmpty) {
                          return const SizedBox.shrink();
                        }

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Text(
                                  entry.key,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? Colors.white : Colors.black87,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                height: 310,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  itemCount: _themeResults[entry.key]!.length,
                                  itemBuilder: (context, itemIndex) {
                                    final result = _themeResults[entry.key]![itemIndex];
                                    return Padding(
                                      padding: EdgeInsets.only(
                                        right: itemIndex ==
                                                _themeResults[entry.key]!.length - 1
                                            ? 0
                                            : 12,
                                      ),
                                      child: GestureDetector(
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  LocationDetailScreen(result: result),
                                            ),
                                          );
                                        },
                                        child: SizedBox(
                                          width: 200,
                                          child: SearchResultCard(
                                            result: result,
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      LocationDetailScreen(result: result),
                                                ),
                                              );
                                            },
                                            onFavoriteTap: () {},
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      childCount: _isLoadingThemes ? 0 : themeTypes.length,
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Écran de chargement - affichable par-dessus le contenu
        if (_isLoadingThemes)
          Container(
            color: Colors.black.withOpacity(0.7),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/icons/logo.png',
                    width: 120,
                    height: 120,
                  ),
                  const SizedBox(height: 40),
                  const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
