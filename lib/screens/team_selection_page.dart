// lib/screens/team_selection_page.dart (ZAMENITE CEO FAJL)

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

//import '../data/hardcoded_teams.dart'; // <-- 1. IMPORTUJEMO NAŠ NOVI FAJL
import '../models/league_model.dart';
import '../models/team_model.dart';

// STRANICA ZA PRIKAZ TIMOVA IZ IZABRANE LIGE
class TeamListPage extends StatefulWidget {
  final League league;
  const TeamListPage({super.key, required this.league});

  @override
  State<TeamListPage> createState() => _TeamListPageState();}

class _TeamListPageState extends State<TeamListPage> {
  late Future<List<Team>> _teamsFuture;

  @override
  void initState() {
    super.initState();
    _teamsFuture = _fetchTeams(widget.league);
  }

  // --- 2. PAMETNA FUNKCIJA ZA DOHVATANJE TIMOVA ---
  Future<List<Team>> _fetchTeams(League league) async {
    // Sada direktno zovemo API za svaku ligu sa njenim ID-jem
    debugPrint("Pokušavam da dohvatim timove sa API-ja za ligu ${league.displayName} (ID: ${league.id}).");
    
    const apiKey = "123";
    final url = Uri.parse('https://www.thesportsdb.com/api/v1/json/$apiKey/eventsseason.php?id=${league.id}');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['events'] != null && data['events'].isNotEmpty) {
        final Map<String, Team> teamsMap = {};
        for (var event in data['events']) {
          if (event['idHomeTeam'] != null && !teamsMap.containsKey(event['idHomeTeam'])) {
            teamsMap[event['idHomeTeam']] = Team(id: event['idHomeTeam'], name: event['strHomeTeam'], badgeUrl: event['strHomeTeamBadge']);
          }
          if (event['idAwayTeam'] != null && !teamsMap.containsKey(event['idAwayTeam'])) {
            teamsMap[event['idAwayTeam']] = Team(id: event['idAwayTeam'], name: event['strAwayTeam'], badgeUrl: event['strAwayTeamBadge']);
          }
        }
        if (teamsMap.isNotEmpty) {
          return teamsMap.values.toList()..sort((a, b) => a.name.compareTo(b.name));
        }
      }
    }
    // Ako dođe do ove tačke, nešto nije u redu
    throw Exception('Nije uspelo učitavanje timova sa API-ja.');
  }

  // Funkcija koja poziva API, sada je odvojena
  // Future<List<Team>> _fetchTeamsFromApi(League league) async {
  //   const apiKey = "123";
  //   final url = Uri.parse('https://www.thesportsdb.com/api/v1/json/$apiKey/eventsseason.php?id=${league.id}');
  //   final response = await http.get(url);

  //   if (response.statusCode == 200) {
  //     final data = jsonDecode(response.body);
  //     if (data['events'] != null) {
  //       final Map<String, Team> teamsMap = {};
  //       for (var event in data['events']) {
  //         if (event['idHomeTeam'] != null && !teamsMap.containsKey(event['idHomeTeam'])) {
  //           teamsMap[event['idHomeTeam']] = Team(id: event['idHomeTeam'], name: event['strHomeTeam'], badgeUrl: event['strHomeTeamBadge']);
  //         }
  //         if (event['idAwayTeam'] != null && !teamsMap.containsKey(event['idAwayTeam'])) {
  //           teamsMap[event['idAwayTeam']] = Team(id: event['idAwayTeam'], name: event['strAwayTeam'], badgeUrl: event['strAwayTeamBadge']);
  //         }
  //       }
  //       if (teamsMap.isNotEmpty) {
  //         return teamsMap.values.toList()..sort((a, b) => a.name.compareTo(b.name));
  //       }
  //     }
  //   }
  //   throw Exception('Failed to load teams from API.');
  // }

  Future<void> _selectTeam(Team team) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selectedTeamId', team.id);
    await prefs.setString('selectedTeamName', team.name);
    await prefs.setString('selectedSport', widget.league.sport);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${team.name} has been selected!')),
      );
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.league.displayName)),
      body: FutureBuilder<List<Team>>(
        future: _teamsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return const Center(child: Text('Could not load teams for this league.'));
          }
          final teams = snapshot.data!;
          return ListView.builder(
            itemCount: teams.length,
            itemBuilder: (context, index) {
              final team = teams[index];
              return ListTile(
                leading: team.badgeUrl != null ? Image.network(team.badgeUrl!, width: 40, errorBuilder: (c, e, s) => const Icon(Icons.shield)) : const Icon(Icons.shield),
                title: Text(team.name),
                onTap: () => _selectTeam(team),
              );
            },
          );
        },
      ),
    );
  }
}

// GLAVNA STRANICA KOJA PRIKAZUJE GRUPISANU LISTU LIGA
class TeamSelectionPage extends StatelessWidget {
  const TeamSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select a League')),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('Football', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ),
          ...footballLeagues.map((league) => _buildLeagueTile(context, league)),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('Basketball', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ),
          ...basketballLeagues.map((league) => _buildLeagueTile(context, league)),
        ],
      ),
    );
  }

  Widget _buildLeagueTile(BuildContext context, League league) {
    return ListTile(
      title: Text(league.displayName),
      trailing: const Icon(Icons.arrow_forward_ios),
      onTap: () async {
        final result = await Navigator.push<bool>(
          context,
          MaterialPageRoute(builder: (context) => TeamListPage(league: league)),
        );
        if (result == true && context.mounted) {
          Navigator.of(context).pop(true);
        }
      },
    );
  }
}