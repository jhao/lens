class LensCard {
  final String id;
  final String title;
  final String description;
  final int colorSeed;

  const LensCard({
    required this.id,
    required this.title,
    required this.description,
    required this.colorSeed,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'colorSeed': colorSeed,
      };

  factory LensCard.fromJson(Map<String, dynamic> json) => LensCard(
        id: json['id'] ?? '',
        title: json['title'] ?? '',
        description: json['description'] ?? '',
        colorSeed: json['colorSeed'] ?? 0,
      );
}
