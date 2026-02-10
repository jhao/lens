import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../widgets/chat_bubble.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _controller = TextEditingController();
  Timer? _timer;
  int _remaining = 300;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remaining == 0) return;
      setState(() => _remaining--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sessionFlow = ref.watch(sessionFlowProvider);
    final notifier = ref.read(sessionFlowProvider.notifier);
    final settings = ref.watch(settingsProvider);
    final whisper = (ModalRoute.of(context)?.settings.arguments as Map?)?['whisper'] == true;
    if (sessionFlow == null) {
      return const Scaffold(body: Center(child: Text('暂无会话')));
    }
    if (sessionFlow.chatMessages.isEmpty) {
      notifier.addChat('S|${settings.nickname}，我们用 5 分钟把情绪安顿一下。先说说发生了什么？');
    }

    final abc = sessionFlow.session.abcRecord;

    return Scaffold(
      appBar: AppBar(
        title: const Text('LENS 对话'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(40),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              '倒计时 ${(_remaining ~/ 60).toString().padLeft(2, '0')}:${(_remaining % 60).toString().padLeft(2, '0')}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          if (whisper)
            Container(
              width: double.infinity,
              color: Theme.of(context).colorScheme.primaryContainer,
              padding: const EdgeInsets.all(12),
              child: const Text('骨传导耳语模式：你的回答只有你能听见。'),
            ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sessionFlow.chatMessages.length,
              itemBuilder: (context, index) {
                final message = sessionFlow.chatMessages[index];
                final isUser = message.startsWith('U|');
                return ChatBubble(message: message.substring(2), isUser: isUser);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.mic),
                  onPressed: () {
                    final sample = _sampleForStep(abc);
                    _controller.text = sample;
                  },
                ),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(hintText: '输入你的描述'),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () async {
                    final text = _controller.text.trim();
                    if (text.isEmpty) return;
                    notifier.addChat('U|$text');
                    _controller.clear();
                    if (abc == null || abc.event.isEmpty) {
                      notifier.updateABC(event: text);
                      notifier.addChat('S|你当时怎么理解这件事？脑子里冒出的第一句话是什么？');
                    } else if (abc.belief.isEmpty) {
                      notifier.updateABC(belief: text);
                      notifier.addChat('S|那一刻情绪怎么样？身体有什么感觉？');
                    } else if (abc.consequence.isEmpty) {
                      notifier.updateABC(consequence: text);
                      notifier.markAbcComplete();
                      notifier.addChat('S|收到，我们进入今日的 LENS 魔法时刻。');
                      await notifier.generateLensCards();
                      if (mounted) {
                        Navigator.pushReplacementNamed(context, '/lens');
                      }
                    }
                  },
                  child: const Text('发送'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _sampleForStep(abc) {
    if (abc == null || abc.event.isEmpty) {
      return '被领导当众点评方案不够清晰。';
    }
    if (abc.belief.isEmpty) {
      return '我是不是又搞砸了，大家会觉得我很不专业。';
    }
    return '心里有点紧，胸口闷闷的。';
  }
}
