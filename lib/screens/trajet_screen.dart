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

            ElevatedButton(
              onPressed: () async {
                final String depart = departController.text.trim();
                final String destination = destinationController.text.trim();
                await FirebaseFirestore.instance.collection("trajets").add({
                  "depart": depart,
                  "destination": destination,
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
          ],
        ),
      ),
    );
  }
}