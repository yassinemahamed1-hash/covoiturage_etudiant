import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';
import 'map_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
class TrajetScreen extends StatefulWidget {
  const TrajetScreen({super.key});

  @override
  State<TrajetScreen> createState() => _TrajetScreenState();
}

class _TrajetScreenState extends State<TrajetScreen> {
  final TextEditingController departController = TextEditingController();
  final TextEditingController destinationController =
  TextEditingController();
  final TextEditingController dateController =
  TextEditingController();
  final TextEditingController heureController =
  TextEditingController();
  LatLng? rendezVousPoint;
  final TextEditingController placesController = TextEditingController();
  final TextEditingController prixController = TextEditingController();
@override
Widget build(BuildContext context)  {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Publier un trajet"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: departController,

              decoration: InputDecoration(
                labelText: "Départ",
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 20),

            TextField(
              controller: destinationController,
              decoration: InputDecoration(
                labelText: "Destination",
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 20),

            const SizedBox(height: 20),

            TextField(
              controller: dateController,
              decoration: const InputDecoration(
                labelText: "Date",
                hintText: " 2/12/2026",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.calendar_today),
              ),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: heureController,
              decoration: const InputDecoration(
                labelText: "Heure",
                hintText: "01:08",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.access_time),
              ),
            ),

            const SizedBox(height: 20),
            TextField(
              controller: placesController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Places (1 à 4)",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.event_seat),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: prixController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Prix par place (DT)",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.attach_money),
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: () async {
                final LatLng? point = await Navigator.push<LatLng>(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MapScreen(),
                  ),
                );

                if (point != null) {
                  setState(() {
                    rendezVousPoint = point;
                  });
                }
              },
              icon: const Icon(Icons.map),
              label: Text(
                rendezVousPoint == null
                    ? "Choisir le point de rendez-vous"
                    : "Point de rendez-vous choisi ✓",
              ),
            ),

            ElevatedButton(
              onPressed: () async {
                final String depart = departController.text.trim();
                final String destination = destinationController.text.trim();
                final String date = dateController.text.trim();
                final String heure = heureController.text.trim();
                final int? places = int.tryParse(placesController.text.trim());
                final double? prix = double.tryParse(prixController.text.trim());
                if (depart.isEmpty || destination.isEmpty || date.isEmpty || heure.isEmpty || rendezVousPoint == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Remplissez tous les champs"),
                    ),
                  );
                  return;
                }

                if (places == null || places < 1 || places > 4) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Les places doivent être entre 1 et 4"),
                    ),
                  );
                  return;
                }

                if (prix == null || prix <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Le prix doit être positif"),
                    ),
                  );
                  return;
                }
                await FirebaseFirestore.instance.collection("trajets").add({
                  "depart": depart,
                  "destination": destination,
                  "date": date,
                  "heure": heure,
                  "placesTotal": places,
                  "placesRestantes": places,
                  "prix": prix,
                  "conducteur": FirebaseAuth.instance.currentUser?.uid,
                  "rendezVousLatitude": rendezVousPoint!.latitude,
                  "rendezVousLongitude": rendezVousPoint!.longitude,
                  "createdAt": FieldValue.serverTimestamp(),


                });
                departController.clear();
                destinationController.clear();
                dateController.clear();
                heureController.clear();
                placesController.clear();
                prixController.clear();
                setState(() {
                  rendezVousPoint = null;
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      "Départ : $depart | Destination : $destination",
                    ),
                  ),
                );
              },
              child: const Text("Publier"),
            ),
            const SizedBox(height: 20),

            const Text(
              "Liste des trajets",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              height: 300,
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("trajets")
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError) {
                    return const Center(
                      child: Text("Erreur de chargement"),
                    );
                  }

                  final trajets = snapshot.data!.docs;

                  if (trajets.isEmpty) {
                    return const Center(
                      child: Text("Aucun trajet disponible"),
                    );
                  }

                  return ListView.builder(
                    itemCount: trajets.length,
                    itemBuilder: (context, index) {
                      final trajet =
                      trajets[index].data() as Map<String, dynamic>;

                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.directions_car),
                          title: Text(
                            "${trajet["depart"]} → ${trajet["destination"]}",
                          ),
                          subtitle: Text(
                            "Date : ${trajet["date"]} | Heure : ${trajet["heure"] ?? "Non définie"}",
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}