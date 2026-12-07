// import 'package:flutter/material.dart';
// import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// const String MAPBOX_ACCESS_TOKEN = "YOUR_PUBLIC_TOKEN_HERE";

// class LocationPickerScreen extends StatefulWidget {
//   const LocationPickerScreen({Key? key}) : super(key: key);

//   @override
//   State<LocationPickerScreen> createState() => _LocationPickerScreenState();
// }

// class _LocationPickerScreenState extends State<LocationPickerScreen> {
//   MapboxMap? mapboxMap;
//   PointAnnotationManager? pointAnnotationManager;
//   String? selectedAddress;
//   LatLng? selectedLatLng;

//   void _onMapCreated(MapboxMap controller) async {
//     mapboxMap = controller;
//     pointAnnotationManager =
//         await controller.annotations.createPointAnnotationManager();
//   }

//   Future<void> _reverseGeocode(double lat, double lng) async {
//     final url = Uri.parse(
//       "https://api.mapbox.com/geocoding/v5/mapbox.places/$lng,$lat.json?access_token=$MAPBOX_ACCESS_TOKEN",
//     );

//     final res = await http.get(url);
//     if (res.statusCode == 200) {
//       final data = json.decode(res.body);
//       if (data["features"].isNotEmpty) {
//         setState(() {
//           selectedAddress = data["features"][0]["place_name"];
//         });
//       }
//     }
//   }

//   void _onMapTap(ScreenCoordinate coordinate) async {
//     final latLng = await mapboxMap!.coordinateForPixel(coordinate);

//     // Clear old markers
//     await pointAnnotationManager!.deleteAll();

//     // Add new marker
//     await pointAnnotationManager!.create(PointAnnotationOptions(
//       geometry: Point(coordinates: Position(latLng.longitude, latLng.latitude)),
//       iconImage: "marker-15",
//     ));

//     setState(() {
//       selectedLatLng = LatLng(latLng.latitude, latLng.longitude);
//     });

//     await _reverseGeocode(latLng.latitude, latLng.longitude);
//   }

//   void _confirmSelection() {
//     if (selectedLatLng != null && selectedAddress != null) {
//       Navigator.pop(context, {
//         "latitude": selectedLatLng!.latitude,
//         "longitude": selectedLatLng!.longitude,
//         "address": selectedAddress,
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Pick a Location"),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.check),
//             onPressed: _confirmSelection,
//           )
//         ],
//       ),
//       body: Stack(
//         children: [
//           MapWidget(
//             onMapCreated: _onMapCreated,
//             cameraOptions: CameraOptions(
//               center: Point(
//                 coordinates: Position(74.274944, 31.436833), // default
//               ),
//               zoom: 12.0,
//             ),
//             onTapListener: _onMapTap,
//           ),
//           if (selectedAddress != null)
//             Positioned(
//               bottom: 20,
//               left: 20,
//               right: 20,
//               child: Card(
//                 color: Colors.white,
//                 child: Padding(
//                   padding: const EdgeInsets.all(8.0),
//                   child: Text(selectedAddress!),
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }
