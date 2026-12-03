import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  LatLng? selectedPoint;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Choisir le point de rendez-vous"),
      ),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: const LatLng(34.0, 9.0),
          initialZoom: 6.0,
          onTap: (tapPosition, point) {
            setState(() {
              selectedPoint = point;
            });
          },
        ),
        children: [
          TileLayer(
            urlTemplate:
            "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
            userAgentPackageName: "com.example.covoiturage_etudiant",
          ),

          if (selectedPoint != null)
            MarkerLayer(
              markers: [
                Marker(
                  point: selectedPoint!,
                  width: 50,
                  height: 50,
                  child: const Icon(
                    Icons.location_pin,
                    color: Colors.red,
                    size: 50,
                  ),
                ),
              ],
            ),
        ],
      ),

      floatingActionButton: selectedPoint == null
          ? null
          : FloatingActionButton.extended(
        onPressed: () {
          Navigator.pop(context, selectedPoint);
        },
        icon: const Icon(Icons.check),
        label: const Text("Confirmer"),
      ),
    );
  }
}