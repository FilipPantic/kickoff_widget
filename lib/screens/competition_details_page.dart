// lib/screens/competition_details_page.dart

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CompetitionDetailsPage extends StatefulWidget {
  final String leagueId;

  const CompetitionDetailsPage({super.key, required this.leagueId});

  @override
  State<CompetitionDetailsPage> createState() => _CompetitionDetailsPageState();
}

class _CompetitionDetailsPageState extends State<CompetitionDetailsPage> {
  bool _isLoading = true;
  Map<String, dynamic>? _leagueData;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchLeagueDetails();
  }

  Future<void> _fetchLeagueDetails() async {
    // API ključ "1" je javni i radi za ovaj endpoint
    const apiKey = "123"; 
    final url = Uri.parse('https://www.thesportsdb.com/api/v1/json/$apiKey/lookupleague.php?id=${widget.leagueId}');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['leagues'] != null && data['leagues'].isNotEmpty) {
          if (mounted) {
            setState(() {
              _leagueData = data['leagues'][0];
            });
          }
        } else {
          throw Exception("League data not found.");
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
        title: Text(_leagueData?['strLeague'] ?? 'Competition Details'),
        backgroundColor: Colors.red[700],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _leagueData == null
                  ? const Center(child: Text("No data available."))
                  : SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            // Logo takmičenja
                            if (_leagueData!['strBadge'] != null)
                              Image.network(
                                _leagueData!['strBadge'],
                                height: 150,
                                errorBuilder: (context, error, stackTrace) => const SizedBox(),
                              ),
                            const SizedBox(height: 16),
                            Text(
                              _leagueData!['strLeague'] ?? 'N/A',
                              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                            Text(
                              "Founded: ${_leagueData!['intFormedYear'] ?? 'N/A'}",
                              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                            ),
                            const SizedBox(height: 24),
                            Card(
                              child: ListTile(
                                leading: const Icon(Icons.sports_soccer),
                                title: const Text("Sport"),
                                subtitle: Text(_leagueData!['strSport'] ?? 'N/A'),
                              ),
                            ),
                             Card(
                              child: ListTile(
                                leading: const Icon(Icons.public),
                                title: const Text("Region"),
                                subtitle: Text(_leagueData!['strCountry'] ?? 'N/A'),
                              ),
                            ),
                            const SizedBox(height: 24),
                            const Text("Description", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Text(
                              _leagueData!['strDescriptionEN'] ?? 'No description available.',
                              textAlign: TextAlign.justify,
                              style: const TextStyle(fontSize: 16, height: 1.5),
                            ),
                          ],
                        ),
                      ),
                    ),
    );
  }
}