import 'package:flutter/material.dart';

class ScenarioScreen extends StatelessWidget {
  const ScenarioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scenarios = [
      ('晨间例行视角设定', '设定今日视角与情绪基调'),
      ('通勤即时转见', '低调私密，耳语模式'),
      ('深度疗愈多维叙事重构', '占位入口，后续扩展'),
      ('社交实时视角辅助', '占位入口，后续扩展'),
      ('睡眠潜意识整合', '占位入口，后续扩展'),
    ];
    return Padding(
      padding: const EdgeInsets.all(20),
      child: ListView(
        children: [
          Text('场景路线图', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          ...scenarios.map(
            (item) => Card(
              child: ListTile(
                title: Text(item.$1),
                subtitle: Text(item.$2),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
