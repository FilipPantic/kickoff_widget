// lib/screens/about_page.dart

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';
import 'package:app_settings/app_settings.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  // Pomoćna funkcija za otvaranje linkova
  void _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      // Možeš dodati neku poruku ako otvaranje linka ne uspe
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About Kickoff Widget'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          if (Platform.isAndroid) ...[
            const Text(
              'Reliability of the Widget',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Some phone manufacturers aggressively kill apps to save battery, which can prevent the widget from updating on time. If you notice that the countdown is not refreshing regularly, you can disable battery optimization for this app.\n\nTo do this, tap the button below to open the app settings, then find the battery optimization option and set it to "Not optimized" or "Don\'t optimize".\n\nThe options could be "Pause app activity" and "Allow app to run in background" depending on your phone model.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                // Otvara direktno podešavanja za optimizaciju baterije
                AppSettings.openAppSettings();
              },
              child: const Text('Open App Settings'),
            ),
            const Divider(height: 40),
          ],
          // Sekcija: ODDRICANJE OD ODGOVORNOSTI
          const Text(
            'Disclaimer',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Kickoff Widget is an unofficial app made by a fan for fans. This app is not affiliated with or endorsed by any football club, league, or governing body. All trademarks, including club names and crests, are the property of their respective owners.',
            style: TextStyle(fontSize: 16),
          ),
          const Divider(height: 40),

          // Sekcija: IZVOR PODATAKA
          const Text(
            'Data Source',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          // Koristimo InkWell da bi tekst bio klikabilan
          InkWell(
            onTap: () => _launchURL('https://www.thesportsdb.com/'),
            child: const Text(
              'The data for matches and teams is provided by TheSportsDB API. We thank TheSportsDB community for their contributions.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.blue, // Boja koja sugeriše da je link
                decoration: TextDecoration.underline,
              ),
            ),
          ),
          const Divider(height: 40),

          // Sekcija: KONTAKT
          const Text(
            'Contact',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'For any questions, suggestions, or issues, you can contact me at:',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 4),
          InkWell(
            onTap: () => _launchURL('mailto:filippanticc@gmail.com'),
            child: const Text(
              'filippanticc@gmail.com',
              style: TextStyle(
                fontSize: 16,
                color: Colors.blue,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}