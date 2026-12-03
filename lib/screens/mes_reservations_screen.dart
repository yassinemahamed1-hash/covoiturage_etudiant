import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'suivi_screen.dart';

class MesReservationsScreen extends StatelessWidget {
  const MesReservationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("Mes réservations")),
      body: user == null
          ? const Center(child: Text("Connectez-vous d'abord"))
          : StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collectionGroup("demandes")
            .where("passager", isEqualTo: user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text("Erreur : ${snapshot.error}"),
              ),
            );
          }

          final demandes = snapshot.data!.docs;

          if (demandes.isEmpty) {
            return const Center(
              child: Text("Vous n'avez aucune réservation"),
            );
          }

          return ListView.builder(
            itemCount: demandes.length,
            itemBuilder: (context, index) {
              final demande =
              demandes[index].data() as Map<String, dynamic>;
              final String trajetId = demande["trajetId"] ?? "";

              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance
                    .collection("trajets")
                    .doc(trajetId)
                    .get(),
                builder: (context, trajetSnapshot) {
                  final trajet = trajetSnapshot.data?.data()
                  as Map<String, dynamic>?;

                  final String titre = trajet == null
                      ? "Chargement..."
                      : "${trajet["depart"]} → ${trajet["destination"]}";

                  final String date = trajet == null
                      ? ""
                      : "Date : ${trajet["date"]} | Heure : ${trajet["heure"]}\n";

                  return Card(
                    child: ListTile(
                      onTap: () {
                        if (demande["statut"] == "acceptée") {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  SuiviScreen(trajetId: trajetId),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Le suivi est disponible après acceptation",
                              ),
                            ),
                          );
                        }
                      },
                      leading: const Icon(Icons.event_seat),
                      title: Text(titre),
                      subtitle: Text(
                        "$date${demande["places"]} place(s) | Statut : ${demande["statut"]}",
                      ),
                      isThreeLine: true,
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}