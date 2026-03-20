// lib/data/hardcoded_teams.dart

import '../models/team_model.dart';

// Lista timova za Superligu Srbije (ažurirana po tvom spisku)
final List<Team> serbianSuperligaTeams = [
  Team(id: "133833", name: "Partizan", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/1ix62c1598807572.png"),
  Team(id: "133987", name: "Crvena zvezda", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/5b7f1e6a1a6b8.png"),
  Team(id: "134638", name: "Vojvodina Novi Sad", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/vcyz2t1598807758.png"),
  Team(id: "134643", name: "Novi Pazar", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/8z3fha1628779956.png"),
  Team(id: "134637", name: "Čukarički", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/4j2i5t1598807661.png"),
  Team(id: "140685", name: "OFK Beograd", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/qpvtrv1534941913.png"),
  Team(id: "138356", name: "Železničar Pančevo", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/kh3k9s1686737523.png"),
  Team(id: "134640", name: "Javor", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/z3649x1598807800.png"),
  Team(id: "140539", name: "IMT", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/9d774p1686737380.png"),
  Team(id: "134641", name: "Radnički 1923", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/q2v29e1598807823.png"),
  Team(id: "134647", name: "Radnički Niš", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/1498141598807886.png"),
  Team(id: "134636", name: "Bačka Topola", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/l5102w1598807621.png"),
  Team(id: "134646", name: "Radnik Surdulica", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/qysyuv1534942078.png"),
  Team(id: "134639", name: "Mladost Lučani", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/x95sy21598807786.png"),
  Team(id: "134648", name: "Spartak Subotica", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/zwwprp1534942188.png"),
  Team(id: "134645", name: "Napredak", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/pxxsyz1534942001.png"),
]..sort((a, b) => a.name.compareTo(b.name));

// Lista timova za Evroligu (usklađena sa slikom)
final List<Team> euroleagueTeams = [
  Team(id: "136066", name: "Anadolu Efes", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/yuywut1472321453.png"),
  Team(id: "136263", name: "AS Monaco", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/g932jx1663085567.png"),
  Team(id: "135088", name: "Baskonia", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/yyswvp1418930869.png"),
  Team(id: "134262", name: "Crvena zvezda", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/ywxvtr1472322470.png"),
  Team(id: "134003", name: "Milano", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/yqxttp1424970425.png"),
  Team(id: "133909", name: "Barcelona", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/qpvxuu1418931163.png"),
  Team(id: "135424", name: "Bayern Munich", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/ytyspq1424362198.png"),
  Team(id: "134256", name: "Fenerbahçe", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/vrqsvq1472321683.png"),
  Team(id: "135243", name: "Lyon-Villeurbanne", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/x4r05p1637778930.png"),
  Team(id: "134015", name: "Maccabi Tel Aviv", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/tqyrwy1424976761.png"),
  Team(id: "133930", name: "Olympiacos", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/uvqurt1418935408.png"),
  Team(id: "133931", name: "Panathinaikos", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/yvuvuy1418935579.png"),
  Team(id: "134265", name: "Partizan", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/wqqxuu1472323337.png"),
  Team(id: "140660", name: "Paris", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/y5v33u1689252063.png"),
  Team(id: "133917", name: "Real Madrid", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/wpxory1418933390.png"),
  Team(id: "134005", name: "Virtus Bologna", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/25h45t1663084779.png"),
  Team(id: "134024", name: "Žalgiris", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/xwupxy1425126129.png"),
  Team(id: "133919", name: "Valencia Basket", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/vqvqtp1418933758.png"), // <-- DODATO
  Team(id: "134017", name: "Hapoel Tel Aviv", badgeUrl: "https://www.thesportsdb.com/images/media/team/badge/yqxttp1424977464.png"), // <-- DODATO
  // Dubai još uvek nije u bazi podataka, pa se ne može dodati.
]..sort((a, b) => a.name.compareTo(b.name));