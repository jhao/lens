import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../widgets/primary_button.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _controller = TextEditingController();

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
      appBar: AppBar(title: const Text('设置')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(labelText: '昵称'),
              onChanged: (value) {
                ref.read(settingsProvider.notifier).update(settings.copyWith(nickname: value));
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: settings.tone,
              decoration: const InputDecoration(labelText: '语气风格'),
              items: const [
                DropdownMenuItem(value: '调侃', child: Text('调侃')),
                DropdownMenuItem(value: '温柔', child: Text('温柔')),
                DropdownMenuItem(value: '专业', child: Text('专业')),
              ],
              onChanged: (value) {
                if (value != null) {
                  ref.read(settingsProvider.notifier).update(settings.copyWith(tone: value));
                }
              },
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('语音播报'),
              value: settings.ttsEnabled,
              onChanged: (value) {
                ref.read(settingsProvider.notifier).update(settings.copyWith(ttsEnabled: value));
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('AI 休假日 / 防沉迷'),
              subtitle: Text('每日最多触发 ${settings.dailyLimit} 次'),
              value: settings.dailyLimit > 0,
              onChanged: (value) {
                ref.read(settingsProvider.notifier).update(
                      settings.copyWith(dailyLimit: value ? 3 : 0),
                    );
              },
            ),
            const SizedBox(height: 12),
            Text('数据与隐私', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            PrimaryButton(
              label: '导出 JSON 到剪贴板',
              onPressed: () async {
                final sessions = ref.read(sessionsProvider);
                final payload = {
                  'settings': settings.toJson(),
                  'sessions': sessions.map((s) => s.toJson()).toList(),
                };
                await Clipboard.setData(ClipboardData(text: const JsonEncoder.withIndent('  ').convert(payload)));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('已复制到剪贴板')), 
                  );
                }
              },
            ),
            const SizedBox(height: 8),
            PrimaryButton(
              label: '清空数据',
              filled: false,
              onPressed: () async {
                await ref.read(sessionsProvider.notifier).clear();
                await ref.read(settingsProvider.notifier).reset();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('已清空数据')), 
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
