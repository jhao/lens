import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../widgets/primary_button.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = TextEditingController();
  bool _ttsEnabled = false;
  bool _morningRitual = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    _controller.text = settings.nickname;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('欢迎来到 LENS', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 12),
              Text('你的 5 分钟情绪急救与认知训练伙伴。', style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 24),
              Expanded(
                child: ListView(
                  children: [
                    _IntroCard(
                      title: '生理触发',
                      description: 'HRV 异常时，LENS 会用拟人化提醒拉你一把。',
                    ),
                    _IntroCard(
                      title: '5 分钟急救',
                      description: '通过 ABC 模型和透镜卡，帮你快速换个视角。',
                    ),
                    _IntroCard(
                      title: '成长印记',
                      description: '每次急救都会沉淀成成长卡片与报告。',
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _controller,
                      decoration: const InputDecoration(labelText: '怎么称呼你？'),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('语音播报（可选增强）'),
                      value: _ttsEnabled,
                      onChanged: (value) => setState(() => _ttsEnabled = value),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('每日晨间仪式'),
                      value: _morningRitual,
                      onChanged: (value) => setState(() => _morningRitual = value),
                    ),
                  ],
                ),
              ),
              PrimaryButton(
                label: '进入 LENS',
                onPressed: () async {
                  await ref.read(settingsProvider.notifier).update(
                        settings.copyWith(
                          onboarded: true,
                          nickname: _controller.text.isEmpty ? settings.nickname : _controller.text,
                          ttsEnabled: _ttsEnabled,
                          morningRitual: _morningRitual,
                        ),
                      );
                  if (mounted) {
                    Navigator.pushReplacementNamed(context, '/home');
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IntroCard extends StatelessWidget {
  final String title;
  final String description;

  const _IntroCard({
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(description),
          ],
        ),
      ),
    );
  }
}
