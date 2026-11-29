import 'dart:math';

class GeoPosition {
  const GeoPosition({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
  });

  final double latitude;
  final double longitude;
  final double accuracy;
}

abstract class LocationService {
  Future<GeoPosition> currentPosition();
}

class DemoLocationService implements LocationService {
  DemoLocationService({int? seed}) : _random = Random(seed);

  final Random _random;

  @override
  Future<GeoPosition> currentPosition() async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    final deltaLatitude = (_random.nextDouble() - 0.5) * 0.0018;
    final deltaLongitude = (_random.nextDouble() - 0.5) * 0.0018;
    return GeoPosition(
      latitude: -18.8792 + deltaLatitude,
      longitude: 47.5079 + deltaLongitude,
      accuracy: 8 + _random.nextDouble() * 14,
    );
  }
}
