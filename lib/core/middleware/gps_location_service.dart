import 'package:geolocator/geolocator.dart';
import '../constants/app_constants.dart';

// GPSLocationService [PKG-SAMS-010-003]
// Retrieves and validates student GPS location during attendance submission
// to ensure attendance is recorded only within the authorized campus area.
class GPSLocationService {
  // UMPSA Pekan campus coordinates — update to actual campus lat/lng
  static const double _campusLat = 3.5388;
  static const double _campusLng = 103.4298;

  // SDD: requestLocation() — Request GPS location from device
  Future<Position?> requestLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }
    if (permission == LocationPermission.deniedForever) return null;

    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (_) {
      return null;
    }
  }

  // SDD: verifyLocation() — Validate whether student is within campus area
  // Uses AppConstants.campusGpsRadiusMeters (500m) from SRS section 3.6
  Future<bool> verifyLocation() async {
    final position = await requestLocation();
    if (position == null) return false;

    final distanceInMeters = Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      _campusLat,
      _campusLng,
    );

    return distanceInMeters <= AppConstants.campusGpsRadiusMeters;
  }

  // Returns the current position as a formatted string for storage in
  // the Attendance model's gpsLocation field (Table 3.5.5)
  Future<String?> getLocationString() async {
    final position = await requestLocation();
    if (position == null) return null;
    return '${position.latitude},${position.longitude}';
  }
}
