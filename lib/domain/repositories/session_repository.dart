import '../entities/interaction_session.dart';

abstract class SessionRepository {
  Future<void> saveSession(InteractionSession session);
  Future<List<InteractionSession>> fetchSessions();
  Future<void> clearSessions();
}
