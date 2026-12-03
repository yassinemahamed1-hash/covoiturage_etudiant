import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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
@override
Widget build(BuildContext context)  {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Publier un trajet"),
      ),
      body: Padding(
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

            ElevatedButton(
              onPressed: () async {
                final String depart = departController.text.trim();
                final String destination = destinationController.text.trim();
                final String date = dateController.text.trim();
                final String heure = heureController.text.trim();
                if (depart.isEmpty || destination.isEmpty || date.isEmpty || heure.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Remplissez tous les champs"),
                    ),
                  );
                  return;
                }
                await FirebaseFirestore.instance.collection("trajets").add({
                  "depart": depart,
                  "destination": destination,
                  "date": date,
                  "createdAt": FieldValue.serverTimestamp(),
                  "heure": heure,
                });
                departController.clear();
                destinationController.clear();
                dateController.clear();
                heureController.clear();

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

            Expanded(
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