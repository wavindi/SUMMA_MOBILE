class PastMatch {
  final String teamA;
  final String teamB;
  final int badgeA;
  final int badgeB;
  final String meta;
  final String date;
  final String dow;
  final bool won;
  final List<List<int>> sets;

  PastMatch({
    required this.teamA,
    required this.teamB,
    required this.badgeA,
    required this.badgeB,
    required this.meta,
    required this.date,
    required this.dow,
    required this.won,
    required this.sets,
  });

  Map<String, dynamic> toJson() {
    return {
      'teamA': teamA,
      'teamB': teamB,
      'badgeA': badgeA,
      'badgeB': badgeB,
      'meta': meta,
      'date': date,
      'dow': dow,
      'won': won,
      'sets': sets,
    };
  }

  factory PastMatch.fromJson(Map<String, dynamic> json) {
    return PastMatch(
      teamA: json['teamA'] as String,
      teamB: json['teamB'] as String,
      badgeA: json['badgeA'] as int,
      badgeB: json['badgeB'] as int,
      meta: json['meta'] as String,
      date: json['date'] as String,
      dow: json['dow'] as String,
      won: json['won'] as bool,
      sets: (json['sets'] as List)
          .map((s) => (s as List).map((v) => v as int).toList())
          .toList(),
    );
  }
}
