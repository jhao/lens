import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../widgets/action_card_widget.dart';

class MicroActionsScreen extends ConsumerWidget {
  const MicroActionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionFlow = ref.watch(sessionFlowProvider);
    if (sessionFlow == null) {
      return const Scaffold(body: Center(child: Text('暂无会话')));
    }
    final actions = sessionFlow.session.microActions;
    final lens = sessionFlow.session.lensCards
        .firstWhere((card) => card.id == sessionFlow.session.selectedLensId);
    return Scaffold(
      appBar: AppBar(title: const Text('微行动建议')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            Text('挑一个你愿意试试的微行动', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            ...actions.map(
              (action) => ActionCardWidget(
                action: action,
                onTap: () async {
                  final notifier = ref.read(sessionFlowProvider.notifier);
                  if (action.isRefreshCard) {
                    await notifier.generateMicroActions(lens);
                  } else {
                    notifier.selectMicroAction(action);
                    if (context.mounted) {
                      Navigator.pushReplacementNamed(context, '/result');
                    }
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
