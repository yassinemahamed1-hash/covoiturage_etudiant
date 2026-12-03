import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'trajet_detail_screen.dart';

class SearchTrajetScreen extends StatefulWidget {
  const SearchTrajetScreen({super.key});

  @override
  State<SearchTrajetScreen> createState() =>
      _SearchTrajetScreenState();

}

class _SearchTrajetScreenState extends State<SearchTrajetScreen> {
  final TextEditingController departController =
  TextEditingController();
  final TextEditingController destinationController =
  TextEditingController();
  bool rechercheLancee = false;
  String departRecherche = "";
  String destinationRecherche = "";
  Widget _buildResultats() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection("trajets").snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return const Center(child: Text("Erreur de chargement"));
        }

        final trajets = snapshot.data!.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final depart = (data["depart"] ?? "").toString().toLowerCase();
          final destination =
          (data["destination"] ?? "").toString().toLowerCase();
          return depart == departRecherche.toLowerCase() &&
              destination == destinationRecherche.toLowerCase();
        }).toList();

        if (trajets.isEmpty) {
          return const Center(child: Text("Aucun trajet trouvé"));
        }

        return ListView.builder(
          itemCount: trajets.length,
          itemBuilder: (context, index) {
            final trajet = trajets[index].data() as Map<String, dynamic>;
            final String trajetId = trajets[index].id;

            return Card(
              child: ListTile(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TrajetDetailScreen(
                        trajetId: trajetId,
                        trajet: trajet,
                      ),
                    ),
                  );
                },
                leading: const Icon(Icons.directions_car),
                title: Text("${trajet["depart"]} → ${trajet["destination"]}"),
                subtitle: Text(
                  "Date : ${trajet["date"]} | Heure : ${trajet["heure"] ?? "Non définie"}\n"
                      "Places restantes : ${trajet["placesRestantes"] ?? "-"} | Prix : ${trajet["prix"] ?? "-"} DT",
                ),
                isThreeLine: true,
              ),
            );
          },
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Rechercher un trajet"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: departController,
              decoration: const InputDecoration(
                labelText: "Départ",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_on),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: destinationController,
              decoration: const InputDecoration(
                labelText: "Destination",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.flag),
              ),

            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  final String depart = departController.text.trim();
                  final String destination =
                  destinationController.text.trim();

                  if (depart.isEmpty || destination.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Remplissez le départ et la destination",
                        ),
                      ),
                    );
                    return;
                  }
                  setState(() {
                    rechercheLancee = true;
                    departRecherche = depart;
                    destinationRecherche = destination;
                  });
                },
                icon: const Icon(Icons.search),
                label: const Text("Rechercher"),
              ),
            ),
            const SizedBox(height: 20),
            if (rechercheLancee) Expanded(child: _buildResultats()),
          ],
        ),
      ),
    );
  }
}