import 'package:google_maps_flutter/google_maps_flutter.dart';

String gMapKey="AIzaSyB_lwX7nBykQejaBBF7-8n5Kd3iMlYKPvs";



//donner une position par défaut pour garentir l'affichage immediat de la carte
 const CameraPosition defaultLocation = CameraPosition(
  target: LatLng(37.42796133580664, -122.085749655962),
  zoom: 14.4746,
);