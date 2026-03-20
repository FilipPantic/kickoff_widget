// lib/widgets/team_display.dart

import 'package:flutter/material.dart';

class TeamDisplay extends StatelessWidget {
  final String teamName;
  final String? badgeUrl;
  final String teamId;
  final String selectedTeamId; // Uskoro ćemo preporučiti promenu imena ovoga

  const TeamDisplay({
    super.key,
    required this.teamName,
    required this.badgeUrl,
    required this.teamId,
    required this.selectedTeamId,
  });

  @override
  Widget build(BuildContext context) {
    // Logika ostaje ista: da li je ovo selektovani tim?
    final bool isSelectedTeam = teamId == selectedTeamId;
    final badgeWidget = _buildTeamBadge(badgeUrl);

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        // --- IZMENA 1: Uklonjen Stack sa zvezdicama ---
        // Sada uvek prikazujemo samo grb, bez obzira da li je tim izabran.
        // Visinu ostavljamo radi konzistentnog rasporeda.
        SizedBox(
          height: 120,
          child: badgeWidget,
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          // --- IZMENA 2: Dinamična boja teksta ---
          child: Text(
            teamName,
            // 'const' je uklonjen jer stil više nije statičan
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              // Ako je tim izabran, boja je amber. Ako nije, boja je podrazumevana (null).
              color: isSelectedTeam ? Colors.amber[700] : null,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildTeamBadge(String? badgeUrl) {
    if (badgeUrl == null || badgeUrl.isEmpty) {
      return Container(
        height: 100, width: 100,
        decoration: BoxDecoration(color: Colors.grey.shade200, shape: BoxShape.circle),
        child: const Icon(Icons.shield_outlined, size: 50, color: Colors.grey),
      );
    }
    return SizedBox(
      height: 100, width: 100,
      child: Image.network(badgeUrl, fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => const Icon(Icons.error_outline, color: Colors.red, size: 50),
      ),
    );
  }
}