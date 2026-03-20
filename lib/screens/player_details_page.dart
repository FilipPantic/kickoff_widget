// lib/screens/player_details_page.dart

import 'package:flutter/material.dart';

class PlayerDetailsPage extends StatelessWidget {
  // Stranica prima mapu sa podacima o igraču preko konstruktora
  final Map<String, dynamic> player;

  const PlayerDetailsPage({super.key, required this.player});

  // Pomoćni vidžet za prikazivanje jednog podatka (npr. "Position: Forward")
  Widget _buildDetailRow(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: Colors.red[700]),
      title: Text(label),
      subtitle: Text(
        value,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Izvlačimo podatke iz mape radi lakšeg korišćenja, sa proverom za null vrednosti
    final playerName = player['strPlayer'] ?? 'Unknown Player';
    final playerImage = player['strCutout'];
    final playerNumber = player['strNumber'] ?? '#';
    final playerPosition = player['strPosition'] ?? 'N/A';
    final playerNationality = player['strNationality'] ?? 'N/A';
    final dateBorn = player['dateBorn'] ?? 'N/A';
    final description = player['strDescriptionEN'] ?? 'No description available.';

    return Scaffold(
      appBar: AppBar(
        title: Text(playerName),
        backgroundColor: Colors.red[700],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Slika igrača
              CircleAvatar(
                radius: 80,
                backgroundColor: Colors.grey.shade200,
                backgroundImage: playerImage != null ? NetworkImage(playerImage) : null,
                child: playerImage == null ? const Icon(Icons.person, size: 80, color: Colors.grey) : null,
              ),
              const SizedBox(height: 16),
              // Ime i broj
              Text(
                playerName,
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              Text(
                "Number: $playerNumber",
                style: TextStyle(fontSize: 20, color: Colors.grey[600]),
              ),
              const SizedBox(height: 24),
              
              // Kartica sa osnovnim podacima
              Card(
                child: Column(
                  children: [
                    _buildDetailRow(Icons.sports_soccer, "Position", playerPosition),
                    const Divider(height: 1),
                    _buildDetailRow(Icons.flag, "Nationality", playerNationality),
                    const Divider(height: 1),
                    _buildDetailRow(Icons.cake, "Date Born", dateBorn),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Opis igrača
              const Text(
                "About",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                textAlign: TextAlign.justify, // Poravnanje teksta
                style: const TextStyle(fontSize: 16, height: 1.5), // Povećan prored
              ),
            ],
          ),
        ),
      ),
    );
  }
}