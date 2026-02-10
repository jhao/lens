import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../providers/app_providers.dart';
import '../widgets/primary_button.dart';

class GrowthDetailScreen extends ConsumerWidget {
  const GrowthDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionId = ModalRoute.of(context)?.settings.arguments as String?;
    final sessions = ref.watch(sessionsProvider);
    final session = sessions.firstWhere((s) => s.id == sessionId, orElse: () => sessions.first);
    final badge = session.growthBadge;
    final selectedLens = session.lensCards.where((lens) => lens.id == session.selectedLensId).firstOrNull;
    final selectedAction =
        session.microActions.where((action) => action.id == session.selectedMicroActionId).firstOrNull;
    if (badge == null) {
      return const Scaffold(body: Center(child: Text('未找到成长印记')));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('成长印记详情')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            Container(
              height: 180,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(
                child: Icon(Icons.auto_awesome, size: 64),
              ),
            ),
            const SizedBox(height: 16),
            Text(badge.title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text('日期 ${DateFormat('yyyy-MM-dd').format(badge.date)}'),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('会话摘要', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text('场景：${session.scenario}'),
                    const SizedBox(height: 8),
                    if (session.abcRecord != null) ...[
                      Text('A 事件：${session.abcRecord!.event}'),
                      Text('B 信念：${session.abcRecord!.belief}'),
                      Text('C 感受：${session.abcRecord!.consequence}'),
                    ],
                    const SizedBox(height: 8),
                    Text('选择的透镜：${selectedLens?.title ?? '-'}'),
                    Text('选择的行动：${selectedAction?.title ?? '-'}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: '分享这张成长印记',
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('已生成分享图片（Demo 占位）')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
