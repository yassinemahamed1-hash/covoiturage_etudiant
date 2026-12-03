import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'demandes_screen.dart';
import 'package:geolocator/geolocator.dart';

class MesTrajetsScreen extends StatelessWidget {
  const MesTrajetsScreen({super.key});
  Future<void> _partagerPosition(
      BuildContext context, String trajetId) async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Permission de localisation refusée")),
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition();

      await FirebaseFirestore.instance
          .collection("positions")
          .doc(trajetId)
          .set({
        "lat": position.latitude,
        "lng": position.longitude,
        "majLe": FieldValue.serverTimestamp(),
        "actif": true,
      });

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Position partagée ✓")),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur : $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("Mes trajets")),
      body: user == null
          ? const Center(child: Text("Connectez-vous d'abord"))
          : StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("trajets")
            .where("conducteur", isEqualTo: user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text("Erreur de chargement"));
          }

          final trajets = snapshot.data!.docs;

          if (trajets.isEmpty) {
            return const Center(
              child: Text("Vous n'avez publié aucun trajet"),
            );
          }

          return ListView.builder(
            itemCount: trajets.length,
            itemBuilder: (context, index) {
              final trajet =
              trajets[index].data() as Map<String, dynamic>;

              final String trajetId = trajets[index].id;

              return Card(
                child: ListTile(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            DemandesScreen(trajetId: trajetId),
                      ),
                    );
                  },
                  leading: const Icon(Icons.directions_car),
                  title: Text(
                    "${trajet["depart"]} → ${trajet["destination"]}",
                  ),
                  subtitle: Text(
                    "Date : ${trajet["date"]} | Heure : ${trajet["heure"]}\n"
                        "Places restantes : ${trajet["placesRestantes"]} / ${trajet["placesTotal"]}",
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.my_location),
                    onPressed: () =>
                        _partagerPosition(context, trajetId),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}