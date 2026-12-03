import 'package:flutter/material.dart';
import 'trajet_screen.dart';
import 'search_trajet_screen.dart';
import 'mes_trajets_screen.dart';
import 'mes_reservations_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Accueil"),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TrajetScreen(),
                  ),
                );
              },
              child: const Text("Publier un trajet"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                    const SearchTrajetScreen(),
                  ),
                );
              },
              child: const Text("Rechercher un trajet"),
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MesTrajetsScreen(),
                  ),
                );
              },
              child: const Text("Mes trajets"),
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MesReservationsScreen(),
                  ),
                );
              },
              child: const Text("Mes réservations"),
            ),
          ],
        ),
      ),
    );
  }
}