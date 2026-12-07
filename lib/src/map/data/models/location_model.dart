import 'package:reminiss/core/utils/typedef.dart';

class LocationModel {

  factory LocationModel.empty() {
    return LocationModel(latitude: 0, longitude: 0);
  }

  factory LocationModel.fromJson(SDMap json) {
    return LocationModel(
      place: json['place'] as String?,
      longitude: json['longitude'] as double,
      latitude: json['latitude'] as double,
    );
  }
  const LocationModel({
    required this.longitude, required this.latitude, this.place,
  });

  final double longitude;
  final double latitude;
  final String? place;

  SDMap toJson() {
    return {'place': place, 'longitude': longitude, 'latitude': latitude};
  }

  @override
  String toString() {
    return 'Location{place: $place, longitude : $longitude, latitude: $latitude}';
  }
}
