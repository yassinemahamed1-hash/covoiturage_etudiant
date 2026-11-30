import 'package:flutter/material.dart';
import 'trajet_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Accueil"),
      ),
      body: Center(
        child: ElevatedButton(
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
      ),
    );
  }
}