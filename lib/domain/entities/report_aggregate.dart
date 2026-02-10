class ReportAggregate {
  final String periodLabel;
  final int sessions;
  final int growthCount;
  final Map<String, int> sceneDistribution;

  const ReportAggregate({
    required this.periodLabel,
    required this.sessions,
    required this.growthCount,
    required this.sceneDistribution,
  });
}
