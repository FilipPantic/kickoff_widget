// lib/screens/home_page.dart

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
//import 'dart:io';

import '../widgets/loading_skeleton.dart';
//import 'package:home_widget/home_widget.dart';
//import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../widgets/team_display.dart';
import '../widgets/form_display.dart';
import 'team_selection_page.dart';
import 'about_page.dart';
import 'competition_details_page.dart';
import 'stadium_details_page.dart';
import '../services/widget_service.dart';

const String androidWidgetName = 'WidgetProvider';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _selectedTeamId;
  String? _selectedTeamName;
  // String? _selectedSport;
  String? _errorMessage;
  bool _hasUpcomingMatch = true;

  bool _isLoading = true;
  String _homeTeamName = "Loading...";
  String _awayTeamName = "";
  String _homeTeamId = "";
  String _awayTeamId = "";
  String? _homeTeamBadgeUrl;
  String? _awayTeamBadgeUrl;
  String _competitionName = "";
  String _matchTimeDisplay = "";
  String _countdownText = "";
  String? _nextMatchLeagueId;
  String _stadiumName = "";
  String _venueId = "";
  List<String> _homeTeamForm = [];
  List<String> _awayTeamForm = [];
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadSelectedTeamAndFetchMatch();
    _checkAndRequestPermissions();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _checkAndRequestPermissions() async {
    if (await Permission.scheduleExactAlarm.isDenied) {
      final status = await Permission.scheduleExactAlarm.request();
      if (status.isPermanentlyDenied && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Dozvola za alarme je potrebna za pouzdan rad vidžeta.'),
            action: SnackBarAction(
              label: 'Podešavanja',
              onPressed: openAppSettings,
            ),
          ),
        );
      }
    }
  }

  Future<void> _loadSelectedTeamAndFetchMatch() async {
    final prefs = await SharedPreferences.getInstance();
    final teamId = prefs.getString('selectedTeamId');
    final teamName = prefs.getString('selectedTeamName');
    // final sport = prefs.getString('selectedSport');

    if (teamId == null) {
      if (mounted) {
        setState(() {
          _selectedTeamId = null;
          _selectedTeamName = null;
          //_selectedSport = null;
          _isLoading = false;
        });
      }
    } else {
      if (mounted) {
        setState(() {
          _selectedTeamId = teamId;
          _selectedTeamName = teamName;
          //_selectedSport = sport;
          _isLoading = true;
        });
        _fetchNextMatch();
      }
    }
  }

  /*Future<void> _fetchNextMatch() async {
    if (mounted) setState(() => _errorMessage = null);

    if (_selectedTeamId == null) {
      if (mounted) setState(() => _homeTeamName = "No team selected.");
      return;
    }

    if (mounted) setState(() => _isLoading = true);

    const apiKey = "123";
    final url = Uri.parse('https://www.thesportsdb.com/api/v1/json/$apiKey/eventsnext.php?id=$_selectedTeamId');

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['events'] != null && data['events'].isNotEmpty) {
          final nextMatch = data['events'][0];
          await updateWidgetData(nextMatch);

          final homeId = nextMatch['idHomeTeam'];
          final awayId = nextMatch['idAwayTeam'];
          final forms = await Future.wait([_fetchTeamForm(homeId), _fetchTeamForm(awayId)]);
          final matchTimeUtc = DateTime.parse('${nextMatch['dateEvent']} ${nextMatch['strTime']}Z');

          if (mounted) {
            setState(() {
              _hasUpcomingMatch = true;
              _homeTeamName = nextMatch['strHomeTeam'];
              _awayTeamName = nextMatch['strAwayTeam'];
              _homeTeamId = homeId;
              _awayTeamId = awayId;
              _homeTeamBadgeUrl = nextMatch['strHomeTeamBadge'];
              _awayTeamBadgeUrl = nextMatch['strAwayTeamBadge'];
              _competitionName = nextMatch['strLeague'];
              _nextMatchLeagueId = nextMatch['idLeague'];
              _venueId = nextMatch['idVenue'] ?? "";
              _homeTeamForm = forms[0];
              _awayTeamForm = forms[1];
              final String venue = nextMatch['strVenue']?.toString() ?? "";
              final String country = nextMatch['strCountry']?.toString() ?? "";
              _stadiumName = [venue, country].where((s) => s.isNotEmpty).join(', ');
              final localTime = matchTimeUtc.toLocal();
              _matchTimeDisplay = "Time: ${localTime.day}/${localTime.month}/${localTime.year} at ${localTime.hour.toString().padLeft(2, '0')}:${localTime.minute.toString().padLeft(2, '0')}";
            });
            _startTimer(matchTimeUtc);
          }
        } else {
          if (mounted) {
            setState(() {
              _hasUpcomingMatch = false;
            });
          }
        }
      } else {
        throw Exception('Server returned an error: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint("Greška u _fetchNextMatch: $e");
      if (mounted) {
        setState(() {
          _errorMessage = "Greška sa konekcijom.\nProverite internet i pokušajte ponovo.";
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }*/
  Future<void> _fetchNextMatch() async {
    if (!mounted) return;
    
    setState(() {
      _errorMessage = null;
      _isLoading = true;
    });

    if (_selectedTeamId == null) {
      if (mounted) {
        setState(() {
          _homeTeamName = "No team selected.";
          _isLoading = false;
        });
      }
      return;
    }

    // Koristimo tvoj API ključ koji si imao u kodu (zameni sa pravim ako nije "123")
    const apiKey = "123"; 
    final url = Uri.parse('https://www.thesportsdb.com/api/v1/json/$apiKey/eventsnext.php?id=$_selectedTeamId');

    try {
      // 1. PRVO AŽURIRAMO VIDŽET (Pozivamo logiku iz servisa)
      // Ovo će u pozadini skinuti slike i poslati podatke Kotlinu
      await updateWidgetDataLogic();

      // 2. POVLAČIMO PODATKE ZA UI APLIKACIJE
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data['events'] != null && data['events'].isNotEmpty) {
          final nextMatch = data['events'][0];
          
          final homeId = nextMatch['idHomeTeam'];
          final awayId = nextMatch['idAwayTeam'];

          // Paralelno povlačimo formu timova (W-D-L)
          final forms = await Future.wait([
            _fetchTeamForm(homeId), 
            _fetchTeamForm(awayId)
          ]);

          final matchTimeUtc = DateTime.parse('${nextMatch['dateEvent']} ${nextMatch['strTime']}Z');
          final localTime = matchTimeUtc.toLocal();

          if (mounted) {
            setState(() {
              _hasUpcomingMatch = true;
              _homeTeamName = nextMatch['strHomeTeam'];
              _awayTeamName = nextMatch['strAwayTeam'];
              _homeTeamId = homeId;
              _awayTeamId = awayId;
              _homeTeamBadgeUrl = nextMatch['strHomeTeamBadge'];
              _awayTeamBadgeUrl = nextMatch['strAwayTeamBadge'];
              _competitionName = nextMatch['strLeague'];
              _nextMatchLeagueId = nextMatch['idLeague'];
              _venueId = nextMatch['idVenue'] ?? "";
              _homeTeamForm = forms[0];
              _awayTeamForm = forms[1];

              // Sređivanje naziva stadiona
              final String venue = nextMatch['strVenue']?.toString() ?? "";
              final String country = nextMatch['strCountry']?.toString() ?? "";
              _stadiumName = [venue, country].where((s) => s.isNotEmpty).join(', ');

              // Formatiranje vremena za prikaz na ekranu
              _matchTimeDisplay = "Time: ${localTime.day}/${localTime.month}/${localTime.year} at ${localTime.hour.toString().padLeft(2, '0')}:${localTime.minute.toString().padLeft(2, '0')}";
            });

            // Pokretanje tajmera za odbrojavanje u aplikaciji
            _startTimer(matchTimeUtc);
          }
        } else {
          // Ako nema zakazanih utakmica (kraj sezone itd.)
          if (mounted) {
            setState(() {
              _hasUpcomingMatch = false;
            });
          }
        }
      } else {
        throw Exception('Server returned an error: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint("Greška u _fetchNextMatch: $e");
      if (mounted) {
        setState(() {
          _errorMessage = "Greška sa konekcijom.\nProverite internet i pokušajte ponovo.";
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<List<String>> _fetchTeamForm(String teamId) async {
    const apiKey = "123";
    final url = Uri.parse('https://www.thesportsdb.com/api/v1/json/$apiKey/eventslast.php?id=$teamId');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['results'] != null) {
          List<String> form = [];
          for (var match in data['results']) {
            if (match['idHomeTeam'] == teamId) {
              if (int.parse(match['intHomeScore']) > int.parse(match['intAwayScore'])) {
                form.add('W');
              } else if (int.parse(match['intHomeScore']) < int.parse(match['intAwayScore'])) {
                form.add('L');
              } else {
                form.add('D');
              }
            } else {
              if (int.parse(match['intAwayScore']) > int.parse(match['intHomeScore'])) {
                form.add('W');
              } else if (int.parse(match['intAwayScore']) < int.parse(match['intHomeScore'])) {
                form.add('L');
              } else {
                form.add('D');
              }
            }
          }
          return form.reversed.toList();
        }
      }
    } catch (e) {
      // Ignoriši grešku
    }
    return [];
  }

  /*Future<void> _updateWidgetData(Map<String, dynamic> matchData) async {
    try {
      final homeBadgeUrl = matchData['strHomeTeamBadge'] as String?;
      final awayBadgeUrl = matchData['strAwayTeamBadge'] as String?;
      final homeBadgePath = await _downloadAndSaveImage(homeBadgeUrl, 'home_badge.png');
      final awayBadgePath = await _downloadAndSaveImage(awayBadgeUrl, 'away_badge.png');
      final isHomeSelected = matchData['idHomeTeam'] == _selectedTeamId;
      final isAwaySelected = matchData['idAwayTeam'] == _selectedTeamId;
      final matchTimeUtc = DateTime.parse('${matchData['dateEvent']} ${matchData['strTime']}Z');
      final localTime = matchTimeUtc.toLocal();
      final formattedTime = "${localTime.day}/${localTime.month}/${localTime.year} at ${localTime.hour.toString().padLeft(2, '0')}:${localTime.minute.toString().padLeft(2, '0')}";

      await HomeWidget.saveWidgetData<String>('home_team_name', matchData['strHomeTeam']);
      await HomeWidget.saveWidgetData<String>('away_team_name', matchData['strAwayTeam']);
      await HomeWidget.saveWidgetData<String>('match_time', formattedTime);
      await HomeWidget.saveWidgetData<String>('match_timestamp', matchTimeUtc.millisecondsSinceEpoch.toString());
      await HomeWidget.saveWidgetData<String>('home_badge_path', homeBadgePath);
      await HomeWidget.saveWidgetData<String>('away_badge_path', awayBadgePath);
      await HomeWidget.saveWidgetData<bool>('is_home_team_selected', isHomeSelected);
      await HomeWidget.saveWidgetData<bool>('is_away_team_selected', isAwaySelected);

      await HomeWidget.updateWidget(androidName: androidWidgetName);
    } catch (e) {
      debugPrint('Error updating widget: $e');
    }
  }

  Future<String?> _downloadAndSaveImage(String? url, String fileName) async {
    if (url == null || url.isEmpty) return null;
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final directory = await getApplicationDocumentsDirectory();
        final filePath = '${directory.path}/$fileName';
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);
        return filePath;
      }
    } catch (e) {
      debugPrint("Error downloading image: $e");
    }
    return null;
  } */

  void _startTimer(DateTime matchTimeUtc) {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final difference = matchTimeUtc.difference(DateTime.now().toUtc());
      String newCountdownText;
      if (difference.isNegative) {
        newCountdownText = "The match is live!";
        timer.cancel();
      } else {
        final days = difference.inDays;
        final hours = difference.inHours % 24;
        final minutes = difference.inMinutes % 60;
        final seconds = difference.inSeconds % 60;
        newCountdownText = '$days d, $hours h, $minutes m, $seconds s';
      }
      if (mounted) setState(() => _countdownText = newCountdownText);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedTeamName ?? "Kickoff Widget"),
        centerTitle: true,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              height: kToolbarHeight + MediaQuery.of(context).padding.top,
              padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top, left: 16.0),
              decoration: BoxDecoration(color: Theme.of(context).primaryColor),
              alignment: Alignment.centerLeft,
              child: const Text('Menu', style: TextStyle(color: Colors.white, fontSize: 20)),
            ),
            ListTile(
              leading: const Icon(Icons.swap_horiz),
              title: const Text('Change Team'),
              onTap: () async {
                Navigator.pop(context);
                final result = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(builder: (context) => const TeamSelectionPage()),
                );
                if (result == true && mounted) {
                  _loadSelectedTeamAndFetchMatch();
                }
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About App'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AboutPage()),
                );
              },
            ),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _fetchNextMatch,
        child: Center(
          child: _isLoading
              ? const LoadingSkeleton()
              : _errorMessage != null
                  ? _buildErrorWidget()
                  : _selectedTeamId == null
                      ? _buildTeamSelectionPrompt()
                      : _buildMatchDetails(),
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_off, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            _errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _fetchNextMatch,
            child: const Text('Pokušaj ponovo'),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamSelectionPrompt() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "No team selected.",
          style: TextStyle(fontSize: 22),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: () async {
            final result = await Navigator.push<bool>(
              context,
              MaterialPageRoute(builder: (context) => const TeamSelectionPage()),
            );
            if (result == true) {
              _loadSelectedTeamAndFetchMatch();
            }
          },
          child: const Text("Select a Team"),
        )
      ],
    );
  }

  Widget _buildMatchDetails() {
    if (!_hasUpcomingMatch) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.calendar_today_outlined, size: 80, color: Colors.grey),
              SizedBox(height: 24),
              Text(
                'Nema zakazanih utakmica',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8),
              Text(
                'Izgleda da je kraj sezone. Proverite ponovo kasnije!',
                style: TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height - kToolbarHeight - MediaQuery.of(context).padding.top,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 20.0),
                  child: Text('Match:', style: TextStyle(fontSize: 20, color: Colors.grey[600])),
                ),
                if (_awayTeamName.isEmpty)
                  Text(_homeTeamName, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold), textAlign: TextAlign.center)
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            FormDisplay(form: _homeTeamForm),
                            TeamDisplay(
                              teamName: _homeTeamName,
                              badgeUrl: _homeTeamBadgeUrl,
                              teamId: _homeTeamId,
                              selectedTeamId: _selectedTeamId!,
                            ),
                          ],
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(top: 90.0, left: 8.0, right: 8.0),
                        child: Text("VS", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            FormDisplay(form: _awayTeamForm),
                            TeamDisplay(
                              teamName: _awayTeamName,
                              badgeUrl: _awayTeamBadgeUrl,
                              teamId: _awayTeamId,
                              selectedTeamId: _selectedTeamId!,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 20),
                InkWell(
                  onTap: () {
                    if (_nextMatchLeagueId != null && _nextMatchLeagueId!.isNotEmpty) {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => CompetitionDetailsPage(leagueId: _nextMatchLeagueId!)));
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Text(_competitionName, style: const TextStyle(fontSize: 22, decoration: TextDecoration.underline), textAlign: TextAlign.center),
                  ),
                ),
                Text(_matchTimeDisplay, style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 4),
                if (_stadiumName.isNotEmpty)
                  InkWell(
                    onTap: () {
                      if (_venueId.isNotEmpty) {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => StadiumDetailsPage(venueId: _venueId)));
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.stadium_outlined, color: Colors.grey[600], size: 20),
                          const SizedBox(width: 8),
                          Flexible(child: Text(_stadiumName, style: TextStyle(fontSize: 18, color: Colors.grey[700], decoration: _venueId.isNotEmpty ? TextDecoration.underline : TextDecoration.none), textAlign: TextAlign.center)),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 40),
                if (_countdownText.isNotEmpty) ...[
                  Text('Until match starts:', style: TextStyle(fontSize: 20, color: Colors.grey[600])),
                  Text(_countdownText, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.red)),
                ]
              ],
            ),
          ),
        ),
      ],
    );
  }
}