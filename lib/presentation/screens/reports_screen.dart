import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/report_aggregate.dart';
import '../providers/app_providers.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  bool _monthly = false;

  @override
  Widget build(BuildContext context) {
    final sessions = ref.watch(sessionsProvider);
    final report = _buildAggregate(sessions, monthly: _monthly);

    return Scaffold(
      appBar: AppBar(title: const Text('周/月报告')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(report.periodLabel, style: Theme.of(context).textTheme.titleLarge),
                Switch(
                  value: _monthly,
                  onChanged: (value) => setState(() => _monthly = value),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _MetricCard(label: '情绪急救次数', value: '${report.sessions}'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricCard(label: '认知成长次数', value: '${report.growthCount}'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('场景分布', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            ...report.sceneDistribution.entries.map(
              (entry) => ListTile(
                title: Text(entry.key),
                trailing: Text('${entry.value} 次'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  ReportAggregate _buildAggregate(List sessions, {required bool monthly}) {
    final now = DateTime.now();
    final filtered = sessions.where((s) {
      final date = s.startedAt as DateTime;
      if (monthly) {
        return date.year == now.year && date.month == now.month;
      }
      final monday = now.subtract(Duration(days: now.weekday - 1));
      return date.isAfter(monday.subtract(const Duration(days: 1)));
    }).toList();

    final sceneDistribution = <String, int>{
      '职场': 0,
      '亲子': 0,
      '自我': 0,
      '社交': 0,
      '睡眠': 0,
    };
    for (final session in filtered) {
      if (session.scenario.contains('通勤')) {
        sceneDistribution['社交'] = sceneDistribution['社交']! + 1;
      } else if (session.scenario.contains('睡眠')) {
        sceneDistribution['睡眠'] = sceneDistribution['睡眠']! + 1;
      } else if (session.scenario.contains('亲子')) {
        sceneDistribution['亲子'] = sceneDistribution['亲子']! + 1;
      } else if (session.scenario.contains('自我')) {
        sceneDistribution['自我'] = sceneDistribution['自我']! + 1;
      } else {
        sceneDistribution['职场'] = sceneDistribution['职场']! + 1;
      }
    }

    return ReportAggregate(
      periodLabel: monthly ? '本月报告' : '本周报告',
      sessions: filtered.length,
      growthCount: filtered.where((s) => s.growthBadge != null).length,
      sceneDistribution: sceneDistribution,
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;

  const _MetricCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.headlineSmall),
          ],
        ),
      ),
    );
  }
}
