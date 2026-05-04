import 'package:find_app/services/google_places_service.dart';

class SearchResult {
  final PlaceDetails details;
  final String placeId;
  final double distanceFromUser; // en km

  SearchResult({
    required this.details,
    required this.placeId,
    this.distanceFromUser = 0.0,
  });

  String get displayName => details.name;
  String get displayAddress => details.address;
  List<String> get images => details.photoUrls;
  double get rating => details.rating;
  String get phoneNumber => details.phoneNumber;
  String get website => details.website;
  bool? get isOpen => details.isOpen;
  double get latitude => details.latitude;
  double get longitude => details.longitude;
}
