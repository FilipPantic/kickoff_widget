// lib/screens/stadium_details_page.dart

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class StadiumDetailsPage extends StatefulWidget {
  final String venueId;

  const StadiumDetailsPage({super.key, required this.venueId});

  @override
  State<StadiumDetailsPage> createState() => _StadiumDetailsPageState();
}

class _StadiumDetailsPageState extends State<StadiumDetailsPage> {
  bool _isLoading = true;
  Map<String, dynamic>? _stadiumData;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchStadiumDetails();
  }

  Future<void> _fetchStadiumDetails() async {
    const apiKey = "123"; // Koristimo ispravan ključ
    final url = Uri.parse('https://www.thesportsdb.com/api/v1/json/$apiKey/lookupvenue.php?id=${widget.venueId}');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['venues'] != null && data['venues'].isNotEmpty) {
          if (mounted) {
            setState(() {
              _stadiumData = data['venues'][0];
            });
          }
        } else {
          throw Exception("Stadium data not found.");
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
        title: Text(_stadiumData?['strVenue'] ?? 'Stadium Details'),
        backgroundColor: Colors.red[700],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _stadiumData == null
                  ? const Center(child: Text("No data available."))
                  : SingleChildScrollView(
                      child: Column(
                        children: [
                          Image.network(
                            _stadiumData!['strThumb'] ?? '',
                            width: double.infinity,
                            height: 250,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 250,
                                color: Colors.grey[300],
                                child: const Icon(Icons.stadium, size: 100, color: Colors.grey),
                              );
                            },
                          ),
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                Text(
                                  _stadiumData!['strVenue'] ?? 'N/A',
                                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.center,
                                ),
                                Text(
                                  _stadiumData!['strLocation'] ?? 'N/A',
                                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                                ),
                                const SizedBox(height: 24),
                                Card(
                                  child: ListTile(
                                    leading: const Icon(Icons.chair_alt_outlined),
                                    title: const Text("Capacity"),
                                    subtitle: Text(_stadiumData!['intCapacity'] ?? 'N/A'),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                const Text("Description", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                Text(
                                  _stadiumData!['strDescriptionEN'] ?? 'No description available.',
                                  textAlign: TextAlign.justify,
                                  style: const TextStyle(fontSize: 16, height: 1.5),
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
    );
  }
}