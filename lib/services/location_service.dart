import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:find_app/models/location_model.dart';
import 'package:find_app/utils/constants.dart';

class LocationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add location
  Future<String> addLocation({
    required LocationModel location,
  }) async {
    try {
      final docRef = await _firestore
          .collection(AppConstants.locationsCollection)
          .add(location.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Erreur lors de l\'ajout du lieu: $e');
    }
  }

  // Get location by ID
  Future<LocationModel?> getLocation({required String locationId}) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.locationsCollection)
          .doc(locationId)
          .get();
      if (doc.exists) {
        return LocationModel.fromMap(doc.data() ?? {}, doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Erreur lors de la récupération du lieu: $e');
    }
  }

  // Get locations by category
  Stream<List<LocationModel>> getLocationsByCategory({
    required String category,
  }) {
    return _firestore
        .collection(AppConstants.locationsCollection)
        .where('category', isEqualTo: category)
        .orderBy('createdAt', descending: true)
        .limit(AppConstants.pageSize)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => LocationModel.fromMap(doc.data(), doc.id)).toList());
  }

  // Get all locations
  Stream<List<LocationModel>> getAllLocations() {
    return _firestore
        .collection(AppConstants.locationsCollection)
        .orderBy('createdAt', descending: true)
        .limit(AppConstants.pageSize)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => LocationModel.fromMap(doc.data(), doc.id)).toList());
  }

  // Search locations by name
  Stream<List<LocationModel>> searchLocations({required String query}) {
    return _firestore
        .collection(AppConstants.locationsCollection)
        .where('name', isGreaterThanOrEqualTo: query)
        .where('name', isLessThan: query + 'z')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => LocationModel.fromMap(doc.data(), doc.id)).toList());
  }

  // Get locations near coordinates
  Future<List<LocationModel>> getLocationsNear({
    required double latitude,
    required double longitude,
    required double radiusInKm,
  }) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.locationsCollection)
          .get();

      final locations = snapshot.docs
          .map((doc) => LocationModel.fromMap(doc.data(), doc.id))
          .toList();

      // Filter by distance (simple implementation)
      return locations.where((location) {
        final distance = _calculateDistance(
          latitude,
          longitude,
          location.latitude,
          location.longitude,
        );
        return distance <= radiusInKm;
      }).toList();
    } catch (e) {
      throw Exception('Erreur lors de la recherche de lieux: $e');
    }
  }

  // Update location
  Future<void> updateLocation({
    required String locationId,
    required LocationModel location,
  }) async {
    try {
      await _firestore
          .collection(AppConstants.locationsCollection)
          .doc(locationId)
          .update(location.toMap());
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour du lieu: $e');
    }
  }

  // Delete location
  Future<void> deleteLocation({required String locationId}) async {
    try {
      await _firestore
          .collection(AppConstants.locationsCollection)
          .doc(locationId)
          .delete();
    } catch (e) {
      throw Exception('Erreur lors de la suppression du lieu: $e');
    }
  }

  // Calculate distance between two coordinates (Haversine formula)
  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const R = 6371; // Earth's radius in km
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1) * cos(lat2) * sin(dLon / 2) * sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  double _toRad(double degree) {
    return degree * pi / 180;
  }

  // ===== GEOCODING METHODS =====

  /// Obtenir la ville à partir des coordonnées
  Future<String> getCityFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    try {
      print('Reverse geocoding pour: $latitude, $longitude');
      
      final placemarks =
          await placemarkFromCoordinates(latitude, longitude);

      print('Placemarks trouvés: ${placemarks.length}');

      if (placemarks.isEmpty) {
        print('Aucun placemark trouvé');
        return 'Localisation non identifiée';
      }

      final placemark = placemarks.first;
      print('Placemark: locality=${placemark.locality}, admin=${placemark.administrativeArea}, country=${placemark.country}');
      
      // Essayer de récupérer la ville dans cet ordre de priorité
      String? city;
      
      if (placemark.locality != null && placemark.locality!.isNotEmpty) {
        city = placemark.locality;
        print('Ville trouvée (locality): $city');
      } else if (placemark.administrativeArea != null && 
                 placemark.administrativeArea!.isNotEmpty) {
        city = placemark.administrativeArea;
        print('Ville trouvée (adminArea): $city');
      } else if (placemark.country != null && 
                 placemark.country!.isNotEmpty) {
        city = placemark.country;
        print('Ville trouvée (country): $city');
      } else {
        print('Aucune ville identifiée');
        return 'Localisation non identifiée';
      }

      return city ?? 'Localisation non identifiée';
    } catch (e) {
      print('Erreur geocoding: $e');
      return 'Erreur lors de la localisation';
    }
  }

  /// Rechercher des coordonnées à partir d'une adresse
  Future<Position?> getCoordinatesFromAddress(String address) async {
    try {
      if (address.trim().isEmpty) {
        print('Adresse vide');
        return null;
      }

      var addressToGeocode = address.trim();
      List<Location> locations = [];

      // Essayer d'abord avec l'adresse complète
      print('Tentative 1: Géocodage de "$addressToGeocode"');
      locations = await locationFromAddress(addressToGeocode);

      // Si ça ne marche pas, extraire juste le premier mot (la ville)
      if (locations.isEmpty) {
        final cityOnly = addressToGeocode.split(',').first.trim();
        if (cityOnly != addressToGeocode) {
          print('Tentative 2: Géocodage de "$cityOnly" (extraction du premier mot)');
          locations = await locationFromAddress(cityOnly);
        }
      }

      // Si ça ne marche toujours pas, ajouter ", France" et réessayer
      if (locations.isEmpty && !addressToGeocode.toLowerCase().contains('france')) {
        final addressWithFrance = '$addressToGeocode, France';
        print('Tentative 3: Géocodage de "$addressWithFrance" (ajout de France)');
        locations = await locationFromAddress(addressWithFrance);
      }

      if (locations.isEmpty) {
        print('Aucune location trouvée pour: $address');
        return null;
      }

      final location = locations.first;

      // Créer une Position valide de manière simple et sûre
      try {
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
          timeLimit: const Duration(seconds: 3),
        );

        // Retourner une nouvelle position avec les coordonnées de l'adresse
        return Position(
          latitude: location.latitude,
          longitude: location.longitude,
          timestamp: DateTime.now(),
          accuracy: 0.0,
          altitude: 0.0,
          altitudeAccuracy: 0.0,
          heading: 0.0,
          headingAccuracy: 0.0,
          speed: 0.0,
          speedAccuracy: 0.0,
        );
      } catch (geoError) {
        // Si getCurrentPosition échoue, créer une position basique
        print('Position actuelle non disponible: $geoError');
        
        // Créer une position simple avec juste les coordonnées essentielles
        return Position(
          latitude: location.latitude,
          longitude: location.longitude,
          timestamp: DateTime.now(),
          accuracy: 0.0,
          altitude: 0.0,
          altitudeAccuracy: 0.0,
          heading: 0.0,
          headingAccuracy: 0.0,
          speed: 0.0,
          speedAccuracy: 0.0,
        );
      }
    } catch (e) {
      print('Erreur reverse geocoding: $e');
      return null;
    }
  }
}
