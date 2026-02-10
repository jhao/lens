import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';

class GrowthGalleryScreen extends ConsumerWidget {
  const GrowthGalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(sessionsProvider);
    final badges = sessions.where((s) => s.growthBadge != null).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('成长画廊')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: badges.isEmpty
            ? const Center(child: Text('还没有成长印记，快去体验一次 LENS。'))
            : GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.85,
                ),
                itemCount: badges.length,
                itemBuilder: (context, index) {
                  final session = badges[index];
                  final badge = session.growthBadge!;
                  return GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, '/detail', arguments: session.id);
                    },
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Center(
                                  child: Icon(Icons.auto_awesome, size: 48),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(badge.title, style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 4),
                            Text('成长值 ${badge.growthValue}', style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
