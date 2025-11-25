import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:math';

class Driver {
  final String id;
  final String name;
  final LatLng location;
  final String carModel;
  final String licensePlate;
  final double rating;
  final String carImage;

  Driver({
    required this.id,
    required this.name,
    required this.location,
    required this.carModel,
    required this.licensePlate,
    required this.rating,
    required this.carImage,
  });
}

List<Driver> generateNearbyDrivers(LatLng userLocation) {
  final Random random = Random();

  List<String> driverNames = [
    "Mouhamed", "Ahmed", "Amir",
    "Adel", "Saleh", "Houssin",
    "Kamel", "Samir", "kasem",
    "Mounir", "Ali", "Omar",
    "Youssef", "Karim", "Bilal"
  ];

  // TOUS les modèles avec leurs images correspondantes
  List<Map<String, String>> vehicleModels = [
    {
      "model": "Toyota Corolla",
      "image": "assets/images/cars/toyota_corolla.png"
    },
    {
      "model": "Honda Civic",
      "image": "assets/images/cars/honda_civic.png"
    },
    {
      "model": "BMW 3 Series",
      "image": "assets/images/cars/bmw_3.png"
    },
    {
      "model": "Mercedes C-Class",
      "image": "assets/images/cars/mercedes_c.png"
    },
    {
      "model": "Audi A4",
      "image": "assets/images/cars/audi_a4.png"
    },
    {
      "model": "Toyota RAV4",
      "image": "assets/images/cars/toyota_rav4.png"
    },
    {
      "model": "Honda CR-V",
      "image": "assets/images/cars/honda_crv.png"
    },
    {
      "model": "Ford Escape",
      "image": "assets/images/cars/ford_escape.png"
    },
    {
      "model": "Honda PCX Scooter",
      "image": "assets/images/cars/honda_pcx.png"
    },
    {
      "model": "Yamaha MT-07",
      "image": "assets/images/cars/yamaha_mt07.png"
    },
    {
      "model": "Kawasaki Ninja 400",
      "image": "assets/images/cars/kawasaki_ninja.png"
    },
    {
      "model": "Toyota Corolla CNG",
      "image": "assets/images/cars/toyota_corolla_cng.png"
    },
    {
      "model": "Honda Civic CNG",
      "image": "assets/images/cars/honda_civic_cng.png"
    },
    {
      "model": "Suzuki Ciaz CNG",
      "image": "assets/images/cars/suzuki_ciaz.png"
    },
    {
      "model": "Hyundai i10 CNG",
      "image": "assets/images/cars/hyundai_i10.png"
    }
  ];

  List<Driver> drivers = [];

  for (int i = 0; i < 15; i++) {
    // Générer des distances plus réalistes (0.5km à 8km)
    double distanceKm = 0.5 + random.nextDouble() * 7.5;
    double bearing = random.nextDouble() * 360;

    LatLng driverLocation = _calculateOffsetLocation(
        userLocation,
        distanceKm,
        bearing
    );

    int vehicleIndex = i % vehicleModels.length;

    drivers.add(Driver(
      id: "driver_${i + 1}",
      name: driverNames[i % driverNames.length],
      location: driverLocation,
      carModel: vehicleModels[vehicleIndex]["model"]!,
      licensePlate: "TUN${1000 + i}",
      rating: double.parse((4.0 + random.nextDouble() * 1.0).toStringAsFixed(1)),
      carImage: vehicleModels[vehicleIndex]["image"]!,
    ));
  }

  return drivers;
}

LatLng _calculateOffsetLocation(LatLng start, double distanceKm, double bearing) {
  const double earthRadius = 6371.0;

  double lat1 = start.latitude * pi / 180;
  double lon1 = start.longitude * pi / 180;
  double bearingRad = bearing * pi / 180;

  double lat2 = asin(sin(lat1) * cos(distanceKm / earthRadius) +
      cos(lat1) * sin(distanceKm / earthRadius) * cos(bearingRad));

  double lon2 = lon1 + atan2(sin(bearingRad) * sin(distanceKm / earthRadius) * cos(lat1),
      cos(distanceKm / earthRadius) - sin(lat1) * sin(lat2));

  return LatLng(lat2 * 180 / pi, lon2 * 180 / pi);
}

// Fonction utilitaire pour calculer la distance entre deux points
double calculateDistanceBetween(LatLng start, LatLng end) {
  const double earthRadius = 6371;

  double lat1 = start.latitude * pi / 180;
  double lon1 = start.longitude * pi / 180;
  double lat2 = end.latitude * pi / 180;
  double lon2 = end.longitude * pi / 180;

  double dLat = lat2 - lat1;
  double dLon = lon2 - lon1;

  double a = sin(dLat/2) * sin(dLat/2) +
      cos(lat1) * cos(lat2) * sin(dLon/2) * sin(dLon/2);

  double c = 2 * atan2(sqrt(a), sqrt(1-a));
  return earthRadius * c;
}