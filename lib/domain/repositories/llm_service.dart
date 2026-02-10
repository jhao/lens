import '../entities/abc_record.dart';
import '../entities/lens_card.dart';
import '../entities/micro_action.dart';
import '../entities/growth_badge.dart';

abstract class LLMService {
  Future<List<LensCard>> generateLensCards({
    required ABCRecord abc,
    required String sessionId,
    required String scenario,
  });

  Future<List<MicroAction>> generateMicroActions({
    required ABCRecord abc,
    required LensCard lensCard,
    required String sessionId,
    required String scenario,
  });

  Future<GrowthBadge> generateGrowthBadge({
    required ABCRecord abc,
    required String sessionId,
    required int sessionIndex,
    required int growthValue,
  });
}
