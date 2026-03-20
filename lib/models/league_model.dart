// lib/models/league_model.dart

class League {
  final String id;
  final String name;
  final String displayName;
  final String sport;

  League({
    required this.id,
    required this.name,
    required this.displayName,
    required this.sport,
  });
}

// Lista fudbalskih liga
final List<League> footballLeagues = [
  League(id: "4328", name: "English Premier League", displayName: "Premier League (England)", sport: "Soccer"),
  League(id: "4335", name: "Spanish La Liga", displayName: "La Liga (Spain)", sport: "Soccer"),
  League(id: "4331", name: "German Bundesliga", displayName: "Bundesliga (Germany)", sport: "Soccer"),
  League(id: "4332", name: "Italian Serie A", displayName: "Serie A (Italy)", sport: "Soccer"),
  League(id: "4334", name: "French Ligue 1", displayName: "Ligue 1 (France)", sport: "Soccer"),
  League(id: "4671", name: "Serbian SuperLiga", displayName: "Superliga (Serbia)", sport: "Soccer"),
];

// Lista košarkaških liga
final List<League> basketballLeagues = [
  League(id: "4387", name: "NBA", displayName: "NBA", sport: "Basketball"), 
  League(id: "4546", name: "EuroLeague", displayName: "EuroLeague", sport: "Basketball"),
  League(id: "4477", name: "Adriatic ABA League", displayName: "ABA Liga", sport: "Basketball"),
];
