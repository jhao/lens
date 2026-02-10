class MicroAction {
  final String id;
  final String title;
  final String description;
  final bool isRefreshCard;

  const MicroAction({
    required this.id,
    required this.title,
    required this.description,
    this.isRefreshCard = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'isRefreshCard': isRefreshCard,
      };

  factory MicroAction.fromJson(Map<String, dynamic> json) => MicroAction(
        id: json['id'] ?? '',
        title: json['title'] ?? '',
        description: json['description'] ?? '',
        isRefreshCard: json['isRefreshCard'] ?? false,
      );
}
