class HRVSnapshot {
  final double before;
  final double after;

  const HRVSnapshot({
    required this.before,
    required this.after,
  });

  Map<String, dynamic> toJson() => {
        'before': before,
        'after': after,
      };

  factory HRVSnapshot.fromJson(Map<String, dynamic> json) => HRVSnapshot(
        before: (json['before'] ?? 0).toDouble(),
        after: (json['after'] ?? 0).toDouble(),
      );
}
