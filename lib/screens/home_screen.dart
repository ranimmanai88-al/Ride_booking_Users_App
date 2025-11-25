import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../mapStyleCustom.dart';
import '../map_info.dart';
import 'package:geolocator/geolocator.dart';
import 'drivers_data.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Completer<GoogleMapController> ControllerGMapCompleter = Completer<GoogleMapController>();

  GoogleMapController? controllerGMapInstance;
  double paddingFromBottomGMap = 0;
  Position? userLivePosition;

  BitmapDescriptor? customUserLocationIcon;
  BitmapDescriptor? customDriverLocationIcon;
  Marker? userLocationMarker;

  Set<Marker> markerSet = {};
  List<Driver> nearbyDriversList = [];
  Driver? selectedDriver;

  void loadCustomLocationIcon(){
    BitmapDescriptor.asset(
        const ImageConfiguration(size: Size(48, 48)),
        "assets/images/user_location_marker.png"
    ).then((icon){
      customUserLocationIcon = icon;
    });

    BitmapDescriptor.asset(
        const ImageConfiguration(size: Size(48, 48)),
        "assets/images/marker_drivers.png"
    ).then((icon){
      customDriverLocationIcon = icon;
    });
  }

  // Cette fonction est celui qui va calculer distance entre position de user avec position de drivers

  double calculateDistance(LatLng start, LatLng end) {
    const double earthRadius = 6371; // Rayon de la Terre en km

    double lat1 = start.latitude * pi / 180;
    double lon1 = start.longitude * pi / 180;
    double lat2 = end.latitude * pi / 180;
    double lon2 = end.longitude * pi / 180;

    double dLat = lat2 - lat1;
    double dLon = lon2 - lon1;

    double a = sin(dLat/2) * sin(dLat/2) +
        cos(lat1) * cos(lat2) *
            sin(dLon/2) * sin(dLon/2);

    double c = 2 * atan2(sqrt(a), sqrt(1-a));
    double distance = earthRadius * c;

    return distance; // Retourne la distance en km
  }

  // Méthode pour la couleur des marqueurs selon distance

  BitmapDescriptor getDriverMarkerColor(double distance) {
    if (distance < 2.0) {
      return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen); // les marqueurs des drivers les plus proches de position de user sont colores avec le vert
    } else if (distance < 5.0) {
      return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange); // les marqueurs qui sont peu proches sont colores avec le vert
    } else {
      return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed); // les drivers le plus loin
    }
  }

  // Trier les drivers par distance par position de user(du plus proche au plus loin)

  void sortDriversByDistance() {
    if (userLivePosition == null) return;

    LatLng userLatLng = LatLng(
        userLivePosition!.latitude,
        userLivePosition!.longitude
    );

    setState(() {
      nearbyDriversList.sort((a, b) {
        double distanceA = calculateDistance(userLatLng, a.location);
        double distanceB = calculateDistance(userLatLng, b.location);
        return distanceA.compareTo(distanceB);
      });
    });
  }

  // Mettre à jour les marqueurs des drivers sur la carte
  void updateDriverMarkersOnMap() {
    if (userLivePosition == null) return;

    // Supprimer les anciens marqueurs de drivers
    markerSet.removeWhere((marker) => marker.markerId.value.startsWith('driver_'));

    // Ajouter les nouveaux marqueurs pour TOUS les drivers
    for (int i = 0; i < nearbyDriversList.length; i++) {
      var driver = nearbyDriversList[i];
      double distance = calculateDistance(
          LatLng(userLivePosition!.latitude, userLivePosition!.longitude),
          driver.location
      );

      markerSet.add(
          Marker(
            markerId: MarkerId("driver_${driver.id}"),
            position: driver.location,
            icon: getDriverMarkerColor(distance),
            infoWindow: InfoWindow(
              title: "${i + 1}. ${driver.name} (${distance.toStringAsFixed(1)}km)",
              snippet: "${driver.carModel} - ★${driver.rating}",
              onTap: () {
                showDriverSelectionDialog(driver);
              },
            ),
          )
      );
    }

    setState(() {});
  }

  // Afficher la boîte de dialogue de sélection du driver
  void showDriverSelectionDialog(Driver driver) {
    double distance = calculateDistance(
        LatLng(userLivePosition!.latitude, userLivePosition!.longitude),
        driver.location
    );

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Choisir ce driver?"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image du véhicule
              Container(
                height: 100,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  image: DecorationImage(
                    image: AssetImage(driver.carImage),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SizedBox(height: 10),
              Text("Driver: ${driver.name}", style: TextStyle(fontWeight: FontWeight.bold)),
              Text("Véhicule: ${driver.carModel}"),
              Text("Plaque: ${driver.licensePlate}"),
              Text("Note: ★${driver.rating.toStringAsFixed(1)}"),
              Text("Distance: ${distance.toStringAsFixed(2)} km"),
              Text("Position: ${_getDistanceRank(driver)}"),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("Annuler"),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  selectedDriver = driver;
                });
                Navigator.pop(context);
                showDriverConfirmation(driver, distance);
              },
              child: Text("Choisir"),
            ),
          ],
        );
      },
    );
  }

  // Obtenir le classement du driver par distance
  String _getDistanceRank(Driver driver) {
    if (userLivePosition == null) return "";

    LatLng userLatLng = LatLng(
        userLivePosition!.latitude,
        userLivePosition!.longitude
    );

    // Créer une liste temporaire pour le classement
    List<Map<String, dynamic>> driversWithDistance = [];

    for (var d in nearbyDriversList) {
      double distance = calculateDistance(userLatLng, d.location);
      driversWithDistance.add({
        'driver': d,
        'distance': distance
      });
    }

    // Trier par distance
    driversWithDistance.sort((a, b) => a['distance'].compareTo(b['distance']));

    // Trouver le rang du driver
    int rank = driversWithDistance.indexWhere((item) => item['driver'].id == driver.id) + 1;

    return "$rank/${nearbyDriversList.length} plus proche";
  }

  // Afficher la confirmation du driver sélectionné
  void showDriverConfirmation(Driver driver, double distance) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Driver sélectionné: ${driver.name}"),
            Text("Distance: ${distance.toStringAsFixed(2)} km - ★${driver.rating}"),
            Text("Classement: ${_getDistanceRank(driver)}"),
          ],
        ),
        duration: Duration(seconds: 4),
        action: SnackBarAction(
          label: "OK",
          onPressed: () {},
        ),
      ),
    );
  }

  obtainUserLivePosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      print("❌ Location services are disabled.");
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      print("🛑 Permission denied again.");
      return;
    }

    if (permission == LocationPermission.deniedForever) {
      print(" ❌ Permission permanently denied. Open settings.");
      await Geolocator.openAppSettings();
      return;
    }

    Position position = await Geolocator.getCurrentPosition();

    setState(() {
      userLivePosition = position;
    });

    LatLng userLatLng = LatLng(position.latitude, position.longitude);

    CameraPosition cp = CameraPosition(target: userLatLng, zoom: 15);

    controllerGMapInstance?.animateCamera(CameraUpdate.newCameraPosition(cp));

    updateUserMarkerOnMap();

    // Trouver les drivers proches après avoir obtenu la position
    findNearbyDrivers();
  }

  // Trouver les drivers les plus proches
  void findNearbyDrivers() {
    if (userLivePosition == null) return;

    LatLng userLatLng = LatLng(
        userLivePosition!.latitude,
        userLivePosition!.longitude
    );

    // Générer des drivers autour de la position utilisateur
    List<Driver> allDrivers = generateNearbyDrivers(userLatLng);

    // TRIER les drivers par distance (plus proche au plus loin)
    allDrivers.sort((a, b) {
      double distanceA = calculateDistance(userLatLng, a.location);
      double distanceB = calculateDistance(userLatLng, b.location);
      return distanceA.compareTo(distanceB);
    });

    setState(() {
      nearbyDriversList = allDrivers;
    });

    // Mettre à jour les marqueurs sur la carte
    updateDriverMarkersOnMap();

    // Afficher un message avec le nombre de drivers
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${allDrivers.length} drivers trouvés - Triés par distance ✓"),
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    loadCustomLocationIcon();
  }

  updateUserMarkerOnMap(){
    if (userLivePosition == null) return;

    LatLng userLatLng = LatLng(userLivePosition!.latitude, userLivePosition!.longitude);

    // Supprimer l'ancien marqueur user s'il existe
    markerSet.removeWhere((m) => m.markerId.value == "userLocation");

    // Ajouter le nouveau marqueur user
    markerSet.add(
        Marker(
          markerId: MarkerId("userLocation"),
          position: userLatLng,
          icon: customUserLocationIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: InfoWindow(title: "Votre position"),
        )
    );

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            padding: EdgeInsets.only(top: 32, bottom: paddingFromBottomGMap),
            mapType: MapType.normal,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            markers: markerSet,
            initialCameraPosition: defaultLocation,
            style: mapStyleCustom,
            onMapCreated: (GoogleMapController mapControllerGoogle) async {
              controllerGMapInstance = mapControllerGoogle;
              ControllerGMapCompleter.complete(controllerGMapInstance);

              setState(() {
                paddingFromBottomGMap = 302;
              });

              await obtainUserLivePosition();
            },
          ),

          // Affichage des drivers proches
          if (nearbyDriversList.isNotEmpty)
            Positioned(
              top: 40,
              left: 10,
              right: 10,
              child: Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 5,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [


                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Drivers à proximité (${nearbyDriversList.length}):",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.sort, size: 14, color: Colors.green),
                            SizedBox(width: 4),
                            Text(
                              "Triés par distance",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),


                    SizedBox(height: 5),
                    Container(
                      height: 80,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: nearbyDriversList.length,
                        itemBuilder: (context, index) {
                          final driver = nearbyDriversList[index];
                          final distance = calculateDistance(
                              LatLng(userLivePosition!.latitude, userLivePosition!.longitude),
                              driver.location
                          );

                          return GestureDetector(
                            onTap: () {
                              showDriverSelectionDialog(driver);
                            },
                            child: Container(
                              width: 160,
                              margin: EdgeInsets.only(right: 10),
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: selectedDriver?.id == driver.id
                                    ? Color(0xFFE3F2FD)
                                    : Color(0xFFFAFAFA),
                                border: Border.all(
                                  color: selectedDriver?.id == driver.id
                                      ? Colors.blue
                                      : _getBorderColorByDistance(distance),
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 20,
                                        height: 20,
                                        decoration: BoxDecoration(
                                          color: _getRankColor(index + 1),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Center(
                                          child: Text(
                                            "${index + 1}",
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 5),
                                      Expanded(
                                        child: Text(
                                          driver.name,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    "${driver.carModel}",
                                    style: TextStyle(fontSize: 10),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                  Row(
                                    children: [
                                      Icon(Icons.star, size: 10, color: Colors.amber),
                                      Text(
                                        "${driver.rating}",
                                        style: TextStyle(fontSize: 10),
                                      ),
                                      SizedBox(width: 8),
                                      Icon(Icons.directions_car, size: 10, color: Colors.blue),
                                      Text(
                                        "${distance.toStringAsFixed(1)}km",
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: _getDistanceColor(distance),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Helper methods pour les couleurs
  Color _getBorderColorByDistance(double distance) {
    if (distance < 2.0) return Colors.green;
    if (distance < 5.0) return Colors.orange;
    return Colors.red;
  }

  Color _getDistanceColor(double distance) {
    if (distance < 2.0) return Colors.green;
    if (distance < 5.0) return Colors.orange;
    return Colors.red;
  }

  Color _getRankColor(int rank) {
    if (rank == 1) return Colors.green;
    if (rank <= 3) return Colors.blue;
    if (rank <= 5) return Colors.orange;
    return Colors.grey;
  }
}