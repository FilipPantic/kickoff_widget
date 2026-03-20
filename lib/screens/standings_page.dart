// lib/screens/standings_page.dart

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class StandingsPage extends StatefulWidget {
  // Više ne primamo defaultLeagueId jer je uvek Bundesliga
  const StandingsPage({super.key});

  @override
  State<StandingsPage> createState() => _StandingsPageState();
}

class _StandingsPageState extends State<StandingsPage> {
  bool _isLoading = true;
  List<dynamic> _standingsData = [];
  String? _error;

  String? _selectedSeason;
  List<String> _seasonList = [];

  // Fiksni ID za Bundesligu
  final String _bundesligaId = "4331";

  @override
  void initState() {
    super.initState();
    _generateSeasonList();
    _selectedSeason = _seasonList.first;

    _fetchStandings(season: _selectedSeason!);
  }

  void _generateSeasonList() {
    final currentYear = DateTime.now().year;
    final currentSeasonStartYear = DateTime.now().month < 7 ? currentYear - 1 : currentYear;

    _seasonList = List.generate(15, (index) {
      final year = currentSeasonStartYear - index;
      return "$year-${year + 1}";
    });
  }

  // Funkcija je sada ponovo jednostavna
  Future<void> _fetchStandings({required String season}) async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
      _standingsData = [];
    });

    const apiKey = "123";
    final url = Uri.parse('https://www.thesportsdb.com/api/v1/json/$apiKey/lookuptable.php?l=$_bundesligaId&s=$season');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['table'] != null) {
          setState(() => _standingsData = data['table']);
        }
      } else {
        throw Exception("Server error: ${response.statusCode}");
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst("Exception: ", ""));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildStandingsTable() {
    if (_standingsData.isEmpty) return const Center(child: Text("No standings data found."));
    return SingleChildScrollView(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: DataTable(
            columnSpacing: 20,
            columns: const [
              DataColumn(label: Text('#')), DataColumn(label: Text('Club')),
              DataColumn(label: Text('P')), DataColumn(label: Text('W')),
              DataColumn(label: Text('D')), DataColumn(label: Text('L')),
              DataColumn(label: Text('GD')), DataColumn(label: Text('Pts')),
            ],
            rows: _standingsData.map<DataRow>((entry) => DataRow(cells: [
              DataCell(Text(entry['intRank']?.toString() ?? '-')),
              DataCell(Text(entry['strTeam']?.toString() ?? 'N/A')),
              DataCell(Text(entry['intPlayed']?.toString() ?? '-')),
              DataCell(Text(entry['intWin']?.toString() ?? '-')),
              DataCell(Text(entry['intDraw']?.toString() ?? '-')),
              DataCell(Text(entry['intLoss']?.toString() ?? '-')),
              DataCell(Text(entry['intGoalDifference']?.toString() ?? '-')),
              DataCell(Text(entry['intPoints']?.toString() ?? '-')),
            ])).toList(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Naslov je sada specifičniji
        title: const Text("Bundesliga Standings"),
        centerTitle: true,
        backgroundColor: Colors.red[700],
      ),
      body: Column(
        children: [
          // Kontejner sada sadrži samo dropdown za sezone
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            color: Theme.of(context).brightness == Brightness.dark ? Colors.grey[850] : Colors.grey[200],
            child: Row(
              children: [
                const Text("Season:", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButton<String>(
                    value: _selectedSeason,
                    isExpanded: true,
                    underline: const SizedBox(),
                    items: _seasonList.map((season) => DropdownMenuItem<String>(
                      value: season,
                      child: Text(season),
                    )).toList(),
                    onChanged: (newValue) {
                      if (newValue != null) {
                        setState(() => _selectedSeason = newValue);
                        _fetchStandings(season: newValue);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(child: Padding(padding: const EdgeInsets.all(16.0), child: Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 16), textAlign: TextAlign.center)))
                    // Uvek se prikazuje tabela
                    : _buildStandingsTable(),
          ),
        ],
      ),
    );
  }
}