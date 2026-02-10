import 'package:hive/hive.dart';

import '../../domain/entities/interaction_session.dart';
import '../../domain/repositories/session_repository.dart';

class HiveSessionRepository implements SessionRepository {
  static const _boxName = 'sessions';

  Future<Box<Map>> _openBox() async {
    return Hive.openBox<Map>(_boxName);
  }

  @override
  Future<List<InteractionSession>> fetchSessions() async {
    final box = await _openBox();
    return box.values
        .map((e) => InteractionSession.fromJson(Map<String, dynamic>.from(e)))
        .toList()
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
  }

  @override
  Future<void> saveSession(InteractionSession session) async {
    final box = await _openBox();
    await box.put(session.id, session.toJson());
  }

  @override
  Future<void> clearSessions() async {
    final box = await _openBox();
    await box.clear();
  }
}
