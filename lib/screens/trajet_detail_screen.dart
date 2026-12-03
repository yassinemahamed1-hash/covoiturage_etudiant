import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TrajetDetailScreen extends StatefulWidget {
  final String trajetId;
  final Map<String, dynamic> trajet;

  const TrajetDetailScreen({
    super.key,
    required this.trajetId,
    required this.trajet,
  });

  @override
  State<TrajetDetailScreen> createState() => _TrajetDetailScreenState();
}

class _TrajetDetailScreenState extends State<TrajetDetailScreen> {
  int placesDemandees = 1;
  bool chargement = false;

  void _message(String texte) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texte)),
    );
  }

  Future<void> _reserver() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _message("Connectez-vous d'abord");
      return;
    }

    final int restantes =
        (widget.trajet["placesRestantes"] as num?)?.toInt() ?? 0;

    if (placesDemandees > restantes) {
      _message("Il ne reste que $restantes place(s)");
      return;
    }

    setState(() => chargement = true);

    try {
      await FirebaseFirestore.instance
          .collection("trajets")
          .doc(widget.trajetId)
          .collection("demandes")
          .doc(user.uid)
          .set({
        "places": placesDemandees,
        "statut": "en attente",
        "creeLe": FieldValue.serverTimestamp(),
        "passager": user.uid,
        "trajetId": widget.trajetId,
      });

      if (!mounted) return;
      _message("Demande envoyée ✓");
    } catch (e) {
      if (!mounted) return;
      _message("Erreur : $e");
    } finally {
      if (mounted) setState(() => chargement = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final trajet = widget.trajet;

    return Scaffold(
      appBar: AppBar(title: const Text("Détail du trajet")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "${trajet["depart"]} → ${trajet["destination"]}",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text("Date : ${trajet["date"]}"),
            Text("Heure : ${trajet["heure"] ?? "Non définie"}"),
            Text("Places restantes : ${trajet["placesRestantes"] ?? "-"}"),
            Text("Prix : ${trajet["prix"] ?? "-"} DT"),
            const SizedBox(height: 30),
            const Text("Nombre de places à réserver :"),
            const SizedBox(height: 10),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 1, label: Text("1 place")),
                ButtonSegment(value: 2, label: Text("2 places")),
              ],
              selected: {placesDemandees},
              onSelectionChanged: (valeur) {
                setState(() => placesDemandees = valeur.first);
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: chargement ? null : _reserver,
                child: chargement
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Text("Réserver"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}