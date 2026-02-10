import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/hive_session_repository.dart';
import '../../data/repositories/hive_settings_repository.dart';
import '../../data/services/hrv_simulator.dart';
import '../../data/services/mock_llm_service.dart';
import '../../domain/entities/abc_record.dart';
import '../../domain/entities/growth_badge.dart';
import '../../domain/entities/hrv_snapshot.dart';
import '../../domain/entities/interaction_session.dart';
import '../../domain/entities/lens_card.dart';
import '../../domain/entities/micro_action.dart';
import '../../domain/repositories/llm_service.dart';
import '../../domain/repositories/session_repository.dart';
import '../../domain/repositories/settings_repository.dart';

final sessionRepositoryProvider = Provider<SessionRepository>((ref) => HiveSessionRepository());
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) => HiveSettingsRepository());
final llmServiceProvider = Provider<LLMService>((ref) => MockLLMService());

final hrvSimulatorProvider = Provider<HrvSimulator>((ref) {
  final simulator = HrvSimulator();
  simulator.start();
  ref.onDispose(simulator.dispose);
  return simulator;
});

final hrvStreamProvider = StreamProvider<double>((ref) {
  final simulator = ref.watch(hrvSimulatorProvider);
  return simulator.stream;
});

class SettingsState {
  final bool onboarded;
  final String nickname;
  final bool ttsEnabled;
  final bool morningRitual;
  final String tone;
  final int dailyLimit;
  final int dailyCount;
  final DateTime lastTriggerDate;

  SettingsState({
    required this.onboarded,
    required this.nickname,
    required this.ttsEnabled,
    required this.morningRitual,
    required this.tone,
    required this.dailyLimit,
    required this.dailyCount,
    required this.lastTriggerDate,
  });

  factory SettingsState.initial() => SettingsState(
        onboarded: false,
        nickname: '朋友',
        ttsEnabled: false,
        morningRitual: false,
        tone: '调侃',
        dailyLimit: 3,
        dailyCount: 0,
        lastTriggerDate: DateTime.now(),
      );

  SettingsState copyWith({
    bool? onboarded,
    String? nickname,
    bool? ttsEnabled,
    bool? morningRitual,
    String? tone,
    int? dailyLimit,
    int? dailyCount,
    DateTime? lastTriggerDate,
  }) {
    return SettingsState(
      onboarded: onboarded ?? this.onboarded,
      nickname: nickname ?? this.nickname,
      ttsEnabled: ttsEnabled ?? this.ttsEnabled,
      morningRitual: morningRitual ?? this.morningRitual,
      tone: tone ?? this.tone,
      dailyLimit: dailyLimit ?? this.dailyLimit,
      dailyCount: dailyCount ?? this.dailyCount,
      lastTriggerDate: lastTriggerDate ?? this.lastTriggerDate,
    );
  }

  Map<String, dynamic> toJson() => {
        'onboarded': onboarded,
        'nickname': nickname,
        'ttsEnabled': ttsEnabled,
        'morningRitual': morningRitual,
        'tone': tone,
        'dailyLimit': dailyLimit,
        'dailyCount': dailyCount,
        'lastTriggerDate': lastTriggerDate.toIso8601String(),
      };

  factory SettingsState.fromJson(Map<String, dynamic> json) => SettingsState(
        onboarded: json['onboarded'] ?? false,
        nickname: json['nickname'] ?? '朋友',
        ttsEnabled: json['ttsEnabled'] ?? false,
        morningRitual: json['morningRitual'] ?? false,
        tone: json['tone'] ?? '调侃',
        dailyLimit: json['dailyLimit'] ?? 3,
        dailyCount: json['dailyCount'] ?? 0,
        lastTriggerDate: DateTime.tryParse(json['lastTriggerDate'] ?? '') ?? DateTime.now(),
      );
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier(this._repository) : super(SettingsState.initial()) {
    _load();
  }

  final SettingsRepository _repository;

  Future<void> _load() async {
    final data = await _repository.fetchSettings();
    if (data.isNotEmpty) {
      state = SettingsState.fromJson(data);
    }
  }

  Future<void> update(SettingsState newState) async {
    state = newState;
    await _repository.saveSettings(state.toJson());
  }

  Future<void> reset() async {
    state = SettingsState.initial();
    await _repository.clearAll();
  }

  Future<void> markTrigger() async {
    final now = DateTime.now();
    final sameDay = now.year == state.lastTriggerDate.year &&
        now.month == state.lastTriggerDate.month &&
        now.day == state.lastTriggerDate.day;
    final count = sameDay ? state.dailyCount + 1 : 1;
    state = state.copyWith(dailyCount: count, lastTriggerDate: now);
    await _repository.saveSettings(state.toJson());
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier(ref.watch(settingsRepositoryProvider));
});

class SessionsNotifier extends StateNotifier<List<InteractionSession>> {
  SessionsNotifier(this._repository) : super(const []) {
    _load();
  }

  final SessionRepository _repository;

  Future<void> _load() async {
    state = await _repository.fetchSessions();
  }

  Future<void> save(InteractionSession session) async {
    await _repository.saveSession(session);
    await _load();
  }

  Future<void> clear() async {
    await _repository.clearSessions();
    state = const [];
  }
}

final sessionsProvider = StateNotifierProvider<SessionsNotifier, List<InteractionSession>>((ref) {
  return SessionsNotifier(ref.watch(sessionRepositoryProvider));
});

class SessionFlowState {
  final InteractionSession session;
  final List<String> chatMessages;
  final bool completedAbc;

  SessionFlowState({
    required this.session,
    required this.chatMessages,
    required this.completedAbc,
  });

  SessionFlowState copyWith({
    InteractionSession? session,
    List<String>? chatMessages,
    bool? completedAbc,
  }) {
    return SessionFlowState(
      session: session ?? this.session,
      chatMessages: chatMessages ?? this.chatMessages,
      completedAbc: completedAbc ?? this.completedAbc,
    );
  }
}

class SessionFlowNotifier extends StateNotifier<SessionFlowState?> {
  SessionFlowNotifier(this._llmService, this._sessionsNotifier) : super(null);

  final LLMService _llmService;
  final SessionsNotifier _sessionsNotifier;

  void startSession(String scenario) {
    final session = InteractionSession(scenario: scenario);
    state = SessionFlowState(session: session, chatMessages: [], completedAbc: false);
  }

  void markRejected() {
    if (state == null) return;
    final updated = state!.session.copyWith(rejected: true);
    state = state!.copyWith(session: updated);
    _sessionsNotifier.save(updated);
  }

  Future<void> recordRejection(String scenario) async {
    final session = InteractionSession(scenario: scenario, rejected: true);
    await _sessionsNotifier.save(session);
  }

  void addChat(String message) {
    if (state == null) return;
    state = state!.copyWith(chatMessages: [...state!.chatMessages, message]);
  }

  void updateABC({String? event, String? belief, String? consequence}) {
    if (state == null) return;
    final current = state!.session.abcRecord ?? const ABCRecord(event: '', belief: '', consequence: '');
    final updated = ABCRecord(
      event: event ?? current.event,
      belief: belief ?? current.belief,
      consequence: consequence ?? current.consequence,
    );
    state = state!.copyWith(session: state!.session.copyWith(abcRecord: updated));
  }

  void markAbcComplete() {
    if (state == null) return;
    state = state!.copyWith(completedAbc: true);
  }

  Future<void> generateLensCards() async {
    if (state == null || state!.session.abcRecord == null) return;
    final cards = await _llmService.generateLensCards(
      abc: state!.session.abcRecord!,
      sessionId: state!.session.id,
      scenario: state!.session.scenario,
    );
    state = state!.copyWith(session: state!.session.copyWith(lensCards: cards));
  }

  Future<void> refreshLensCards() async {
    if (state == null) return;
    final count = state!.session.lensRefreshCount + 1;
    final cards = await _llmService.generateLensCards(
      abc: state!.session.abcRecord!,
      sessionId: '${state!.session.id}-$count',
      scenario: state!.session.scenario,
    );
    state = state!.copyWith(
      session: state!.session.copyWith(lensCards: cards, lensRefreshCount: count),
    );
  }

  void selectLens(LensCard card) {
    if (state == null) return;
    state = state!.copyWith(session: state!.session.copyWith(selectedLensId: card.id));
  }

  Future<void> generateMicroActions(LensCard lens) async {
    if (state == null || state!.session.abcRecord == null) return;
    final actions = await _llmService.generateMicroActions(
      abc: state!.session.abcRecord!,
      lensCard: lens,
      sessionId: state!.session.id,
      scenario: state!.session.scenario,
    );
    final refreshCard = MicroAction(
      id: '${state!.session.id}-refresh',
      title: '不给面子',
      description: '再来一组新的行动建议',
      isRefreshCard: true,
    );
    state = state!.copyWith(session: state!.session.copyWith(microActions: [...actions, refreshCard]));
  }

  void selectMicroAction(MicroAction action) {
    if (state == null) return;
    state = state!.copyWith(session: state!.session.copyWith(selectedMicroActionId: action.id));
  }

  void updateHrvSnapshot(HRVSnapshot snapshot) {
    if (state == null) return;
    state = state!.copyWith(session: state!.session.copyWith(hrvSnapshot: snapshot));
  }

  Future<void> generateGrowthBadge(int growthValue, int sessionIndex) async {
    if (state == null || state!.session.abcRecord == null) return;
    final badge = await _llmService.generateGrowthBadge(
      abc: state!.session.abcRecord!,
      sessionId: state!.session.id,
      sessionIndex: sessionIndex,
      growthValue: growthValue,
    );
    final updated = state!.session.copyWith(growthBadge: badge);
    state = state!.copyWith(session: updated);
    await _sessionsNotifier.save(updated);
  }

  Future<void> persist() async {
    if (state == null) return;
    await _sessionsNotifier.save(state!.session);
  }
}

final sessionFlowProvider = StateNotifierProvider<SessionFlowNotifier, SessionFlowState?>((ref) {
  return SessionFlowNotifier(ref.watch(llmServiceProvider), ref.watch(sessionsProvider.notifier));
});

final latestGrowthBadgeProvider = Provider<GrowthBadge?>((ref) {
  final sessions = ref.watch(sessionsProvider);
  return sessions.map((e) => e.growthBadge).whereType<GrowthBadge>().firstOrNull;
});

extension FirstOrNullExtension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
