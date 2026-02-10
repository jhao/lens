class GrowthBadge {
  final String id;
  final String title;
  final DateTime date;
  final int sessionIndex;
  final int growthValue;
  final String illustration;

  const GrowthBadge({
    required this.id,
    required this.title,
    required this.date,
    required this.sessionIndex,
    required this.growthValue,
    required this.illustration,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'date': date.toIso8601String(),
        'sessionIndex': sessionIndex,
        'growthValue': growthValue,
        'illustration': illustration,
      };

  factory GrowthBadge.fromJson(Map<String, dynamic> json) => GrowthBadge(
        id: json['id'] ?? '',
        title: json['title'] ?? '',
        date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
        sessionIndex: json['sessionIndex'] ?? 0,
        growthValue: json['growthValue'] ?? 0,
        illustration: json['illustration'] ?? '',
      );
}
