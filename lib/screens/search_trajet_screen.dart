import 'package:flutter/material.dart';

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
                  });
                },
                icon: const Icon(Icons.search),
                label: const Text("Rechercher"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}