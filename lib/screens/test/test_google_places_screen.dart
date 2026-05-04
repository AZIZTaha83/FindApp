import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:find_app/services/google_places_service.dart';
import 'package:find_app/utils/app_colors.dart';
import 'package:find_app/models/search_result_model.dart';
import 'package:find_app/widgets/search_result_card.dart';
import 'package:find_app/screens/location_detail/location_detail_screen.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';

class TestGooglePlacesScreen extends ConsumerStatefulWidget {
  const TestGooglePlacesScreen({super.key});

  @override
  ConsumerState<TestGooglePlacesScreen> createState() => _TestGooglePlacesScreenState();
}

class _TestGooglePlacesScreenState extends ConsumerState<TestGooglePlacesScreen> {
  final GooglePlacesService _service = GooglePlacesService();
  final TextEditingController _searchController = TextEditingController();
  final stt.SpeechToText _speechToText = stt.SpeechToText();
  
  List<SearchResult> _results = [];
  bool _isLoading = false;
  bool _showResults = false;
  bool _isListening = false;
  String? _error;

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final predictions = await _service.searchPlaces(input: query);
      
      List<SearchResult> results = [];
      for (var prediction in predictions.take(10)) {
        try {
          final details = await _service.getPlaceDetails(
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
        _results = results;
        _showResults = true;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = 'Erreur: ${e.toString()}';
      });
    }
  }

  Future<void> _startListening() async {
    // Demander l'autorisation du microphone
    final status = await Permission.microphone.request();
    
    if (!status.isGranted) {
      setState(() => _error = 'Permission au microphone refusée');
      return;
    }

    if (!_speechToText.isAvailable) {
      setState(() => _error = 'Reconnaissance vocale non disponible');
      return;
    }

    if (!_speechToText.isListening) {
      bool available = await _speechToText.initialize(
        onError: (error) {
          print('Erreur voix: $error');
          setState(() => _error = 'Erreur: ${error.errorMsg}');
        },
        onStatus: (status) => print('Status: $status'),
      );

      if (available) {
        setState(() => _isListening = true);
        _speechToText.listen(
          onResult: (result) {
            setState(() {
              _searchController.text = result.recognizedWords;
              if (result.finalResult) {
                _isListening = false;
                // Lancer la recherche après la reconnaissance finale
                _performSearch(result.recognizedWords);
              }
            });
          },
        );
      }
    } else {
      _speechToText.stop();
      setState(() => _isListening = false);
    }
  }

  void _showVoiceDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F2E),
        title: const Text(
          '🎤 Écoute...',
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: 3,
                ),
              ),
              child: const Icon(
                Icons.mic,
                color: Colors.white,
                size: 50,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _searchController.text.isEmpty
                  ? 'Parlez maintenant...'
                  : _searchController.text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              _speechToText.stop();
              setState(() => _isListening = false);
              Navigator.pop(context);
            },
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _showResults ? _buildResultsView() : _buildMainView(),
    );
  }

  Widget _buildMainView() {
    return SafeArea(
      child: Stack(
        children: [
          // Contenu principal
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Cercle cliquable avec logo
                GestureDetector(
                  onTap: () {
                    _searchController.clear();
                    _showVoiceDialog();
                    _startListening();
                  },
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                        width: 3,
                      ),
                    ),
                    child: Image.asset(
                      'assets/icons/logo.png',
                      width: 100,
                      height: 100,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  'Appuyez pour chercher',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // Loading indicator
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.7),
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.primary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildResultsView() {
    return SafeArea(
      child: Column(
        children: [
          // Header avec bouton retour
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _showResults = false;
                      _results = [];
                      _searchController.clear();
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.primary),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${_results.length} résultats trouvés',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Liste des résultats
          Expanded(
            child: _results.isEmpty && !_isLoading
                ? Center(
                    child: Text(
                      'Aucun résultat',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _results.length,
                    itemBuilder: (context, index) {
                      final result = _results[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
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
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
