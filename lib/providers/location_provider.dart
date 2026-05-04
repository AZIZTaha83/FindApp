import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:find_app/models/location_model.dart';
import 'package:find_app/services/location_service.dart';

final locationServiceProvider = Provider((ref) => LocationService());

// Get all locations
final allLocationsProvider = StreamProvider<List<LocationModel>>((ref) {
  final locationService = ref.watch(locationServiceProvider);
  return locationService.getAllLocations();
});

// Get locations by category
final locationsByCategoryProvider =
    StreamProvider.family<List<LocationModel>, String>((ref, category) {
  final locationService = ref.watch(locationServiceProvider);
  return locationService.getLocationsByCategory(category: category);
});

// Search locations
final searchLocationsProvider = StreamProvider.family<List<LocationModel>, String>((ref, query) {
  final locationService = ref.watch(locationServiceProvider);
  if (query.isEmpty) {
    return locationService.getAllLocations();
  }
  return locationService.searchLocations(query: query);
});

// Location notifier for adding new locations
class LocationNotifier extends Notifier<void> {
  final LocationService locationService;

  LocationNotifier(this.locationService);

  @override
  void build() {}

  Future<void> addLocation(LocationModel location) async {
    try {
      await locationService.addLocation(location: location);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateLocation({
    required String locationId,
    required LocationModel location,
  }) async {
    try {
      await locationService.updateLocation(
        locationId: locationId,
        location: location,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteLocation({required String locationId}) async {
    try {
      await locationService.deleteLocation(locationId: locationId);
    } catch (e) {
      rethrow;
    }
  }
}

final locationNotifierProvider = NotifierProvider<LocationNotifier, void>(() {
  final locationService = LocationService();
  return LocationNotifier(locationService);
});
