import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:find_app/services/google_places_service.dart';

// Instance du service
final googlePlacesServiceProvider = Provider<GooglePlacesService>((ref) {
  return GooglePlacesService();
});

// Rechercher des lieux
final searchPlacesProvider =
    FutureProvider.family<List<PlacePrediction>, String>((ref, query) async {
  if (query.isEmpty) {
    return [];
  }
  final service = ref.read(googlePlacesServiceProvider);
  return service.searchPlaces(input: query);
});

// Récupérer les détails d'un lieu
final placeDetailsProvider =
    FutureProvider.family<PlaceDetails, String>((ref, placeId) async {
  final service = ref.read(googlePlacesServiceProvider);
  return service.getPlaceDetails(placeId: placeId);
});

// Récupérer les lieux proches
final nearbyPlacesProvider = FutureProvider.family<
    List<NearbyPlace>,
    ({double latitude, double longitude, int radiusMeters})>((ref, params) async {
  final service = ref.read(googlePlacesServiceProvider);
  return service.getNearbyPlaces(
    latitude: params.latitude,
    longitude: params.longitude,
    radiusMeters: params.radiusMeters,
  );
});

// Géocodage inverse
final reverseGeocodeProvider = FutureProvider.family<
    String,
    ({double latitude, double longitude})>((ref, params) async {
  final service = ref.read(googlePlacesServiceProvider);
  return service.reverseGeocode(
    latitude: params.latitude,
    longitude: params.longitude,
  );
});
