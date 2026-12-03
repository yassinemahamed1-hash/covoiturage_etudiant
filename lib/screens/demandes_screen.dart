import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DemandesScreen extends StatelessWidget {
  final String trajetId;

  const DemandesScreen({super.key, required this.trajetId});
  Future<void> _accepter(BuildContext context, String demandeId) async {
    final db = FirebaseFirestore.instance;
    final trajetRef = db.collection("trajets").doc(trajetId);
    final demandeRef = trajetRef.collection("demandes").doc(demandeId);

    try {
      await db.runTransaction((transaction) async {
        final trajetDoc = await transaction.get(trajetRef);
        final demandeDoc = await transaction.get(demandeRef);

        final int restantes =
            (trajetDoc.data()?["placesRestantes"] as num?)?.toInt() ?? 0;
        final int demandees =
            (demandeDoc.data()?["places"] as num?)?.toInt() ?? 0;
        final String statut = demandeDoc.data()?["statut"] ?? "";

        if (statut != "en attente") {
          throw Exception("Cette demande a déjà été traitée");
        }

        if (demandees > restantes) {
          throw Exception("Il ne reste que $restantes place(s)");
        }

        transaction.update(trajetRef, {
          "placesRestantes": restantes - demandees,
        });
        transaction.update(demandeRef, {"statut": "acceptée"});
      });

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Demande acceptée ✓")),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst("Exception: ", ""))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Demandes reçues")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("trajets")
            .doc(trajetId)
            .collection("demandes")
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text("Erreur de chargement"));
          }

          final demandes = snapshot.data!.docs;

          if (demandes.isEmpty) {
            return const Center(child: Text("Aucune demande pour ce trajet"));
          }

          return ListView.builder(
            itemCount: demandes.length,
            itemBuilder: (context, index) {
              final demande = demandes[index].data() as Map<String, dynamic>;

              final String demandeId = demandes[index].id;
              final String statut = demande["statut"] ?? "";

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.person),
                  title: Text("${demande["places"]} place(s) demandée(s)"),
                  subtitle: Text("Statut : $statut"),
                  trailing: statut == "en attente"
                      ? ElevatedButton(
                    onPressed: () => _accepter(context, demandeId),
                    child: const Text("Accepter"),
                  )
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }
}