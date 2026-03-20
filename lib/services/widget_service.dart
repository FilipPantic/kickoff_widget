import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:home_widget/home_widget.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> updateWidgetDataLogic() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final teamId = prefs.getString('selectedTeamId');
    
    if (teamId == null) {
      print("WIDGET SERVICE: TeamId je NULL. Odaberi tim u aplikaciji!");
      return;
    }

    const apiKey = "123"; // TVOJ KLJUČ
    final url = Uri.parse('https://www.thesportsdb.com/api/v1/json/$apiKey/eventsnext.php?id=$teamId');

    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['events'] != null && data['events'].isNotEmpty) {
        final nextMatch = data['events'][0];
        
        final directory = await getApplicationDocumentsDirectory();
        
        // Skidanje slika
        Future<String?> _download(String? url, String name) async {
          if (url == null) return null;
          final r = await http.get(Uri.parse(url));
          final f = File('${directory.path}/$name');
          await f.writeAsBytes(r.bodyBytes);
          return f.path;
        }

        final hPath = await _download(nextMatch['strHomeTeamBadge'], 'h_badge.png');
        final aPath = await _download(nextMatch['strAwayTeamBadge'], 'a_badge.png');

        final matchTimeUtc = DateTime.parse('${nextMatch['dateEvent']} ${nextMatch['strTime']}Z');
        final localTime = matchTimeUtc.toLocal();
        final formattedTime = "${localTime.day}/${localTime.month}/${localTime.year} at ${localTime.hour.toString().padLeft(2, '0')}:${localTime.minute.toString().padLeft(2, '0')}";

        // SLANJE PODATAKA
        await HomeWidget.saveWidgetData('home_team_name', nextMatch['strHomeTeam']);
        await HomeWidget.saveWidgetData('away_team_name', nextMatch['strAwayTeam']);
        await HomeWidget.saveWidgetData('match_time', formattedTime);
        await HomeWidget.saveWidgetData('match_timestamp', matchTimeUtc.millisecondsSinceEpoch.toString());
        await HomeWidget.saveWidgetData('home_badge_path', hPath);
        await HomeWidget.saveWidgetData('away_badge_path', aPath);
        
        // DODAJEMO OVE DVE LINIJE DA BUDEMO SIGURNI
        await HomeWidget.saveWidgetData('is_home_team_selected', nextMatch['idHomeTeam'] == teamId);
        await HomeWidget.saveWidgetData('is_away_team_selected', nextMatch['idAwayTeam'] == teamId);

        await HomeWidget.updateWidget(androidName: 'WidgetProvider');
        print("WIDGET SERVICE: PODACI SU USPEŠNO POSLATI VIDŽETU!");
      }
    }
  } catch (e) {
    print("WIDGET SERVICE ERROR: $e");
  }
}