// lib/screens/squad_page.dart

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'player_details_page.dart'; // NOVI IMPORT

class SquadPage extends StatefulWidget {
  const SquadPage({super.key});

  @override
  State<SquadPage> createState() => _SquadPageState();
}

class _SquadPageState extends State<SquadPage> {
  bool _isLoading = true;
  List<dynamic> _playerList = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchSquad();
  }

  Future<void> _fetchSquad() async {
    const apiKey = "123";
    const teamId = "133664";
    final url = Uri.parse('https://www.thesportsdb.com/api/v1/json/$apiKey/lookup_all_players.php?id=$teamId');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['player'] != null) {
          List<dynamic> players = data['player'];
          
          players.sort((a, b) {
            int numA = int.tryParse(a['strNumber'] ?? '') ?? 999;
            int numB = int.tryParse(b['strNumber'] ?? '') ?? 999;
            return numA.compareTo(numB);
          });
          
          if (mounted) {
            setState(() {
              _playerList = players;
            });
          }

        } else {
          throw Exception("Could not find player data.");
        }
      } else {
        throw Exception("Server error: ${response.statusCode}");
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceFirst("Exception: ", "");
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Squad"),
        centerTitle: true,
        backgroundColor: Colors.red[700],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Padding(padding: const EdgeInsets.all(16.0), child: Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 16), textAlign: TextAlign.center)))
              : ListView.builder(
                  itemCount: _playerList.length,
                  itemBuilder: (context, index) {
                    final player = _playerList[index];
                    final imageUrl = player['strCutout'];

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.grey.shade200,
                          backgroundImage: imageUrl != null ? NetworkImage(imageUrl) : null,
                          child: imageUrl == null ? const Icon(Icons.person, color: Colors.grey) : null,
                        ),
                        title: Text(
                          player['strPlayer'] ?? 'Unknown Player',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          "${player['strPosition'] ?? 'N/A'} - ${player['strNationality'] ?? 'N/A'}"
                        ),
                        trailing: Text(
                          player['strNumber'] ?? '#',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red),
                        ),
                        // --- NOVI onTap ---
                        onTap: () {
                          // Navigacija na stranicu sa detaljima
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PlayerDetailsPage(player: player),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}