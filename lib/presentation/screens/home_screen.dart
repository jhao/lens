import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../widgets/hrv_trend_widget.dart';
import '../widgets/primary_button.dart';
import '../widgets/stat_card.dart';
import 'growth_gallery_screen.dart';
import 'reports_screen.dart';
import 'scenario_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _index = 0;
  final List<double> _history = [];
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final value = ref.read(hrvSimulatorProvider).current;
      setState(() {
        _history.add(value);
        if (_history.length > 20) {
          _history.removeAt(0);
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      _DashboardTab(history: _history),
      const ScenarioScreen(),
      const GrowthGalleryScreen(),
      const ReportsScreen(),
      const SettingsScreen(),
    ];
    return Scaffold(
      body: SafeArea(child: tabs[_index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: '首页'),
          NavigationDestination(icon: Icon(Icons.map), label: '场景'),
          NavigationDestination(icon: Icon(Icons.collections), label: '成长'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: '报告'),
          NavigationDestination(icon: Icon(Icons.settings), label: '设置'),
        ],
      ),
    );
  }
}

class _DashboardTab extends ConsumerStatefulWidget {
  final List<double> history;

  const _DashboardTab({required this.history});

  @override
  ConsumerState<_DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends ConsumerState<_DashboardTab> {
  bool _alerted = false;

  @override
  Widget build(BuildContext context) {
    ref.listen<double>(hrvStreamProvider, (previous, next) {
      final value = next.value ?? 0;
      if (value > 90 && !_alerted) {
        _alerted = true;
        _triggerSOS(context, ref);
      }
      if (value < 85) {
        _alerted = false;
      }
    });
    final hrv = ref.watch(hrvStreamProvider).value ?? ref.read(hrvSimulatorProvider).current;
    final sessions = ref.watch(sessionsProvider);
    final growthBadge = ref.watch(latestGrowthBadgeProvider);
    final todaysCount = sessions.where((s) {
      final now = DateTime.now();
      return s.startedAt.year == now.year && s.startedAt.month == now.month && s.startedAt.day == now.day;
    }).length;
    final growthValue = sessions.map((s) => s.growthBadge?.growthValue ?? 0).fold(0, (a, b) => a + b);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: ListView(
        children: [
          Text('LENS 仪表盘', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('实时 HRV', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text('${hrv.toStringAsFixed(1)} ms', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  HrvTrendWidget(values: widget.history.isEmpty ? [hrv, hrv + 1] : widget.history),
                  const SizedBox(height: 12),
                  PrimaryButton(
                    label: '模拟异常飙升',
                    onPressed: () => _triggerSOS(context, ref, manual: true),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (growthBadge != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('最近成长印记', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(growthBadge.title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text('成长值 ${growthBadge.growthValue}'),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: StatCard(label: '今日急救', value: '$todaysCount 次')),
              const SizedBox(width: 12),
              Expanded(child: StatCard(label: '本周成长值', value: '$growthValue')),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('快捷入口', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  PrimaryButton(
                    label: '通勤即时转见（骨传导耳语）',
                    onPressed: () {
                      _startSession(context, ref, scenario: '通勤即时转见', whisper: true);
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _triggerSOS(BuildContext context, WidgetRef ref, {bool manual = false}) {
    final settings = ref.read(settingsProvider);
    final todayLimitReached = settings.dailyCount >= settings.dailyLimit;
    if (todayLimitReached) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('AI 休假日提醒'),
          content: const Text('今天触发次数已达上限，明天继续吧。'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('知道了')),
          ],
        ),
      );
      return;
    }
    showDialog(
      context: context,
      builder: (_) => _SOSDialog(onAccept: (action) {
        Navigator.pop(context);
        if (action == _SOSAction.tryNow) {
          _startSession(context, ref, scenario: '主动急救', whisper: false);
        } else if (action == _SOSAction.remindLater) {
          Timer(const Duration(minutes: 5), () {
            if (context.mounted) {
              _triggerSOS(context, ref);
            }
          });
        } else {
          ref.read(sessionFlowProvider.notifier).recordRejection('主动急救');
        }
      }),
    );
    if (manual) {
      ref.read(hrvSimulatorProvider).spike();
    }
  }

  void _startSession(BuildContext context, WidgetRef ref, {required String scenario, required bool whisper}) async {
    await ref.read(settingsProvider.notifier).markTrigger();
    ref.read(sessionFlowProvider.notifier).startSession(scenario);
    if (context.mounted) {
      Navigator.pushNamed(context, '/chat', arguments: {'whisper': whisper});
    }
  }
}

enum _SOSAction { tryNow, remindLater, refuse }

class _SOSDialog extends ConsumerWidget {
  final void Function(_SOSAction) onAccept;

  const _SOSDialog({required this.onAccept});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final tone = settings.tone;
    final nickname = settings.nickname;
    final message = switch (tone) {
      '温柔' => '嗨 $nickname，我感受到你的压力有点高，想试试 5 分钟急救吗？',
      '专业' => '检测到 HRV 异常波动。建议立即启动 5 分钟情绪急救。',
      _ => '$nickname，心跳有点炸了，要不要让我救个场？',
    };
    return AlertDialog(
      title: const Text('LENS 主动启动'),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => onAccept(_SOSAction.refuse), child: const Text('给我滚')),
        TextButton(onPressed: () => onAccept(_SOSAction.remindLater), child: const Text('回头再说')),
        FilledButton(onPressed: () => onAccept(_SOSAction.tryNow), child: const Text('试试就试试')),
      ],
    );
  }
}
