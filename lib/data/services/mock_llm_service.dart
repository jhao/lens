import 'dart:math';

import '../../core/utils/seeded_random.dart';
import '../../domain/entities/abc_record.dart';
import '../../domain/entities/growth_badge.dart';
import '../../domain/entities/lens_card.dart';
import '../../domain/entities/micro_action.dart';
import '../../domain/repositories/llm_service.dart';

class MockLLMService implements LLMService {
  @override
  Future<List<LensCard>> generateLensCards({
    required ABCRecord abc,
    required String sessionId,
    required String scenario,
  }) async {
    final random = SeededRandom(sessionId + scenario);
    final candidates = [
      (
        '成长机会视角',
        '这次经历像一次升级邀请，也许是在提示你可以练习新的表达方式。'
      ),
      (
        '系统视角',
        '事情可能只是系统流程的一部分，而不是针对你个人的否定。'
      ),
      (
        '关系视角',
        '对方的反应可能源自他们自己的压力，不完全是对你的评价。'
      ),
      (
        '资源视角',
        '你已经拥有一些可用资源，比如支持你的同事或过往经验。'
      ),
      (
        '时间线视角',
        '把这件事放进更长的时间线里，也许只是今天的一个小插曲。'
      ),
    ];
    candidates.shuffle(Random((sessionId + scenario).hashCode));

    return List.generate(3, (index) {
      final pick = candidates[index % candidates.length];
      return LensCard(
        id: '$sessionId-lens-$index',
        title: pick.$1,
        description: '${pick.$2} 结合你的事件：${abc.event}',
        colorSeed: 0xFFB8C4FF + random.nextInt(0x00123456),
      );
    });
  }

  @override
  Future<List<MicroAction>> generateMicroActions({
    required ABCRecord abc,
    required LensCard lensCard,
    required String sessionId,
    required String scenario,
  }) async {
    final random = SeededRandom(sessionId + lensCard.id);
    final actions = [
      ('写一句温柔的自我回应', '把你希望听到的话写下来，发给自己。'),
      ('走到窗边深呼吸', '连续 6 次缓慢呼吸，感受呼气更长。'),
      ('三分钟梳理重点', '列出你能控制的 3 件事，再挑 1 件先做。'),
      ('喝一口水并放松肩膀', '轻轻转动肩膀 3 圈。'),
      ('发送一个求助信号', '选一个你信任的人，发一句“想听你说说”。'),
    ];
    actions.shuffle(Random((sessionId + lensCard.id).hashCode));

    return List.generate(3, (index) {
      final pick = actions[index % actions.length];
      return MicroAction(
        id: '$sessionId-action-$index',
        title: pick.$1,
        description: '${pick.$2}（贴合场景：$scenario）',
      );
    });
  }

  @override
  Future<GrowthBadge> generateGrowthBadge({
    required ABCRecord abc,
    required String sessionId,
    required int sessionIndex,
    required int growthValue,
  }) async {
    final random = SeededRandom(sessionId);
    final keyword = abc.event.split(RegExp(r'\s+')).first;
    final titles = [
      '$keyword 的小风波',
      '$keyword 引发的波纹',
      '地铁上的一条消息',
      '一页PPT激起的小风波',
    ];
    return GrowthBadge(
      id: '$sessionId-badge',
      title: titles[random.nextInt(titles.length)],
      date: DateTime.now(),
      sessionIndex: sessionIndex,
      growthValue: growthValue,
      illustration: 'placeholder',
    );
  }
}
