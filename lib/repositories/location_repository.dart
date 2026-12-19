import 'package:geolocator/geolocator.dart';

class AppPosition {
  final double lat, lng, accuracy;
  final bool isMocked;
  AppPosition(this.lat, this.lng, this.accuracy, this.isMocked);
}

class LocationException implements Exception {
  final String message;
  LocationException(this.message);
}

abstract class LocationRepository {
  Future<AppPosition> currentPosition();
  double distanceBetween(double lat1, double lng1, double lat2, double lng2);
}

class GeolocatorLocationRepository implements LocationRepository {
  @override
  Future<AppPosition> currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw LocationException('Location is turned off. Turn on GPS.');
    }
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied) {
      throw LocationException('Location permission was denied.');
    }
    if (perm == LocationPermission.deniedForever) {
      throw LocationException(
          'Location permission is blocked. Enable it in the app settings.');
    }
    final p = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );
    return AppPosition(p.latitude, p.longitude, p.accuracy, p.isMocked);
  }

  @override
  double distanceBetween(double lat1, double lng1, double lat2, double lng2) =>
      Geolocator.distanceBetween(lat1, lng1, lat2, lng2);
}