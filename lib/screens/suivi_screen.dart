import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SuiviScreen extends StatelessWidget {
  final String trajetId;

  const SuiviScreen({super.key, required this.trajetId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Suivi en direct")),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("trajets")
            .doc(trajetId)
            .snapshots(),
        builder: (context, trajetSnapshot) {
          if (!trajetSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final trajet =
          trajetSnapshot.data!.data() as Map<String, dynamic>?;

          if (trajet == null) {
            return const Center(child: Text("Trajet introuvable"));
          }

          final LatLng rdv = LatLng(
            (trajet["rendezVousLatitude"] as num).toDouble(),
            (trajet["rendezVousLongitude"] as num).toDouble(),
          );

          return StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection("positions")
                .doc(trajetId)
                .snapshots(),
            builder: (context, positionSnapshot) {
              final position =
              positionSnapshot.data?.data() as Map<String, dynamic>?;

              final bool actif = position != null && position["actif"] == true;

              final LatLng? conducteur = actif
                  ? LatLng(
                (position["lat"] as num).toDouble(),
                (position["lng"] as num).toDouble(),
              )
                  : null;

              return Stack(
                children: [
                  FlutterMap(
                    options: MapOptions(
                      initialCenter: conducteur ?? rdv,
                      initialZoom: 13.0,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                        "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                        userAgentPackageName:
                        "com.example.covoiturage_etudiant",
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: rdv,
                            width: 50,
                            height: 50,
                            child: const Icon(
                              Icons.location_pin,
                              color: Colors.red,
                              size: 50,
                            ),
                          ),
                          if (conducteur != null)
                            Marker(
                              point: conducteur,
                              width: 50,
                              height: 50,
                              child: const Icon(
                                Icons.directions_car,
                                color: Colors.blue,
                                size: 40,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  if (!actif)
                    Positioned(
                      top: 10,
                      left: 10,
                      right: 10,
                      child: Card(
                        child: const Padding(
                          padding: EdgeInsets.all(12),
                          child: Text(
                            "Le conducteur n'a pas encore partagé sa position",
                          ),
                        ),
                      ),
                    ),
                  const Positioned(
                    bottom: 4,
                    right: 4,
                    child: Text(
                      "© OpenStreetMap",
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}