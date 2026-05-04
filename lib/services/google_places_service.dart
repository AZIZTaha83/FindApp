import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:find_app/config/external_services_config.dart';

class GooglePlacesService {
  // Clé API Google Places depuis la configuration
  static const String _apiKey = ExternalServicesConfig.googlePlacesApiKey;
  static const String _placesUrl = 'https://maps.googleapis.com/maps/api/place';

  /// Rechercher des lieux par texte
  /// Retourne une liste de suggestions avec adresse et place_id
  Future<List<PlacePrediction>> searchPlaces({
    required String input,
    String? sessionToken,
  }) async {
    try {
      final String url =
          '$_placesUrl/autocomplete/json?input=$input&key=$_apiKey&language=fr&components=country:fr';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final predictions = json['predictions'] as List;

        return predictions
            .map((p) => PlacePrediction(
                  placeId: p['place_id'],
                  mainText: p['structured_formatting']['main_text'],
                  secondaryText: p['structured_formatting']['secondary_text'] ?? '',
                  description: p['description'],
                ))
            .toList();
      } else {
        throw Exception('Erreur lors de la recherche: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur de recherche de lieux: $e');
    }
  }

  /// Récupérer les détails d'un lieu (coordonnées, téléphone, URL, etc.)
  Future<PlaceDetails> getPlaceDetails({required String placeId}) async {
    try {
      final String url =
          '$_placesUrl/details/json?place_id=$placeId&key=$_apiKey&language=fr&fields=formatted_address,geometry,name,opening_hours,international_phone_number,website,photos,types,rating,review';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final result = json['result'];

        // Récupérer les URLs des photos
        final List<String> photoUrls = [];
        if (result['photos'] != null) {
          for (var photo in result['photos']) {
            final photoUrl = _getPhotoUrl(photo['photo_reference']);
            photoUrls.add(photoUrl);
          }
        }

        return PlaceDetails(
          name: result['name'] ?? '',
          address: result['formatted_address'] ?? '',
          latitude: result['geometry']['location']['lat'] ?? 0.0,
          longitude: result['geometry']['location']['lng'] ?? 0.0,
          phoneNumber: result['international_phone_number'] ?? '',
          website: result['website'] ?? '',
          photoUrls: photoUrls,
          rating: (result['rating'] as num?)?.toDouble() ?? 0.0,
          types: List<String>.from(result['types'] ?? []),
          isOpen: result['opening_hours']?['open_now'],
        );
      } else {
        throw Exception('Erreur lors de la récupération des détails: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur lors de la récupération des détails du lieu: $e');
    }
  }

  /// Récupérer les lieux à proximité
  Future<List<NearbyPlace>> getNearbyPlaces({
    required double latitude,
    required double longitude,
    required int radiusMeters,
    String? type,
    String? keyword,
  }) async {
    try {
      String url =
          '$_placesUrl/nearbysearch/json?location=$latitude,$longitude&radius=$radiusMeters&key=$_apiKey&language=fr';

      if (type != null) {
        url += '&type=$type';
      }
      if (keyword != null) {
        url += '&keyword=$keyword';
      }

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final results = json['results'] as List;

        return results
            .map((r) => NearbyPlace(
                  placeId: r['place_id'],
                  name: r['name'],
                  address: r['vicinity'],
                  latitude: r['geometry']['location']['lat'],
                  longitude: r['geometry']['location']['lng'],
                  types: List<String>.from(r['types'] ?? []),
                  photoUrl: r['photos'] != null && r['photos'].isNotEmpty
                      ? _getPhotoUrl(r['photos'][0]['photo_reference'])
                      : null,
                  rating: (r['rating'] as num?)?.toDouble() ?? 0.0,
                  isOpen: r['opening_hours']?['open_now'],
                ))
            .toList();
      } else {
        throw Exception('Erreur lors de la recherche de lieux proches: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur lors de la recherche de lieux proches: $e');
    }
  }

  /// Récupérer l'URL d'une photo
  String _getPhotoUrl(String photoReference) {
    return '$_placesUrl/photo?maxwidth=400&photoreference=$photoReference&key=$_apiKey';
  }

  /// Récupérer l'URL d'une photo avec dimensions personnalisées
  String getPhotoUrl({
    required String photoReference,
    int maxWidth = 400,
  }) {
    return '$_placesUrl/photo?maxwidth=$maxWidth&photoreference=$photoReference&key=$_apiKey';
  }

  /// Récoder les coordonnées en adresse
  Future<String> reverseGeocode({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final String url =
          '$_placesUrl/geocode/json?latlng=$latitude,$longitude&key=$_apiKey&language=fr';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final results = json['results'] as List;

        if (results.isNotEmpty) {
          return results.first['formatted_address'];
        }
        return 'Adresse inconnue';
      } else {
        throw Exception('Erreur lors du géocodage inverse: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur lors du géocodage inverse: $e');
    }
  }
}

/// Modèle pour une prédiction de lieu
class PlacePrediction {
  final String placeId;
  final String mainText;
  final String secondaryText;
  final String description;

  PlacePrediction({
    required this.placeId,
    required this.mainText,
    required this.secondaryText,
    required this.description,
  });

  @override
  String toString() => '$mainText, $secondaryText';
}

/// Modèle pour les détails d'un lieu
class PlaceDetails {
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final String phoneNumber;
  final String website;
  final List<String> photoUrls;
  final double rating;
  final List<String> types;
  final bool? isOpen;

  PlaceDetails({
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.phoneNumber,
    required this.website,
    required this.photoUrls,
    required this.rating,
    required this.types,
    this.isOpen,
  });
}

/// Modèle pour un lieu proche
class NearbyPlace {
  final String placeId;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final List<String> types;
  final String? photoUrl;
  final double rating;
  final bool? isOpen;

  NearbyPlace({
    required this.placeId,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.types,
    this.photoUrl,
    required this.rating,
    this.isOpen,
  });
}
