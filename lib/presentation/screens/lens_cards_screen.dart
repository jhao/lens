import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../widgets/lens_card_widget.dart';
import '../widgets/primary_button.dart';

class LensCardsScreen extends ConsumerWidget {
  const LensCardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionFlow = ref.watch(sessionFlowProvider);
    if (sessionFlow == null) {
      return const Scaffold(body: Center(child: Text('暂无会话')));
    }
    final cards = sessionFlow.session.lensCards;
    final selectedId = sessionFlow.session.selectedLensId;
    return Scaffold(
      appBar: AppBar(title: const Text('透镜卡选择')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('请选择一个更能接受的视角', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: cards
                    .map(
                      (card) => LensCardWidget(
                        card: card,
                        selected: selectedId == card.id,
                        onTap: () => ref.read(sessionFlowProvider.notifier).selectLens(card),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final notifier = ref.read(sessionFlowProvider.notifier);
                      if (sessionFlow.session.lensRefreshCount >= 2) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('不给面子次数用完，直接进入下一步。')),
                        );
                        final fallback = cards.isNotEmpty ? cards.first : null;
                        if (fallback != null) {
                          notifier.selectLens(fallback);
                          await notifier.generateMicroActions(fallback);
                          if (context.mounted) {
                            Navigator.pushReplacementNamed(context, '/micro');
                          }
                        }
                        return;
                      }
                      await notifier.refreshLensCards();
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('不给面子，重新生成'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PrimaryButton(
                    label: '就它了',
                    onPressed: selectedId == null
                        ? null
                        : () async {
                            final notifier = ref.read(sessionFlowProvider.notifier);
                            final selected = cards.firstWhere((c) => c.id == selectedId);
                            await notifier.generateMicroActions(selected);
                            if (context.mounted) {
                              Navigator.pushReplacementNamed(context, '/micro');
                            }
                          },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: selectedId == null
                  ? null
                  : () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('已生成透镜卡分享图（Demo 占位）')),
                      );
                    },
              icon: const Icon(Icons.share),
              label: const Text('分享这张透镜卡'),
            ),
          ],
        ),
      ),
    );
  }
}
