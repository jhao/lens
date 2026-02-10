import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/hrv_snapshot.dart';
import '../providers/app_providers.dart';
import '../widgets/primary_button.dart';

class ResultScreen extends ConsumerWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionFlow = ref.watch(sessionFlowProvider);
    if (sessionFlow == null) {
      return const Scaffold(body: Center(child: Text('暂无会话')));
    }
    final session = sessionFlow.session;
    final snapshot = session.hrvSnapshot ?? _generateSnapshot(ref);
    final growthValue = _calculateGrowth(session, snapshot, ref);

    return Scaffold(
      appBar: AppBar(title: const Text('效果展示')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('哈哈，我啥也不说了，你自己看看结果', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 24),
            Text('HRV 前后对比', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: snapshot.before, end: snapshot.after),
              duration: const Duration(seconds: 2),
              builder: (context, value, _) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('干预前 ${snapshot.before.toStringAsFixed(1)} ms'),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: (value / 120).clamp(0, 1),
                      minHeight: 10,
                    ),
                    const SizedBox(height: 12),
                    Text('干预后 ${snapshot.after.toStringAsFixed(1)} ms'),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('成长值 +$growthValue', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    const Text('有效降低压力指数 ✅'),
                  ],
                ),
              ),
            ),
            const Spacer(),
            PrimaryButton(
              label: '生成成长印记',
              onPressed: () async {
                final sessions = ref.read(sessionsProvider);
                await ref.read(sessionFlowProvider.notifier).generateGrowthBadge(
                      growthValue,
                      sessions.length + 1,
                    );
                if (context.mounted) {
                  Navigator.pushReplacementNamed(context, '/gallery');
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  int _calculateGrowth(session, snapshot, WidgetRef ref) {
    var value = 0;
    if (session.abcRecord?.isComplete == true) value += 20;
    if (session.selectedLensId != null) value += 20;
    if (session.selectedMicroActionId != null) value += 20;
    final delta = max(0, snapshot.before - snapshot.after);
    value += (delta / 30 * 30).round().clamp(0, 30);
    final sessions = ref.read(sessionsProvider);
    final consecutive = _countConsecutiveDays(sessions);
    value += min(consecutive, 10);
    return value.clamp(0, 100);
  }

  int _countConsecutiveDays(List sessions) {
    if (sessions.isEmpty) return 0;
    final dates = sessions.map((s) => s.startedAt as DateTime).toList()..sort((a, b) => b.compareTo(a));
    var count = 1;
    for (var i = 1; i < dates.length; i++) {
      final diff = dates[i - 1].difference(dates[i]).inDays;
      if (diff == 1) {
        count++;
      } else {
        break;
      }
    }
    return count;
  }

  HRVSnapshot _generateSnapshot(WidgetRef ref) {
    final hrv = ref.read(hrvSimulatorProvider).current;
    final after = (hrv - 8).clamp(40, 120).toDouble();
    final snapshot = HRVSnapshot(before: hrv, after: after);
    ref.read(sessionFlowProvider.notifier).updateHrvSnapshot(snapshot);
    ref.read(sessionFlowProvider.notifier).persist();
    return snapshot;
  }
}
