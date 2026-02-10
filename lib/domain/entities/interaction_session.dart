import 'package:uuid/uuid.dart';

import 'abc_record.dart';
import 'growth_badge.dart';
import 'hrv_snapshot.dart';
import 'lens_card.dart';
import 'micro_action.dart';

class InteractionSession {
  final String id;
  final DateTime startedAt;
  final String scenario;
  final ABCRecord? abcRecord;
  final List<LensCard> lensCards;
  final String? selectedLensId;
  final List<MicroAction> microActions;
  final String? selectedMicroActionId;
  final HRVSnapshot? hrvSnapshot;
  final GrowthBadge? growthBadge;
  final bool rejected;
  final int lensRefreshCount;

  InteractionSession({
    String? id,
    DateTime? startedAt,
    required this.scenario,
    this.abcRecord,
    this.lensCards = const [],
    this.selectedLensId,
    this.microActions = const [],
    this.selectedMicroActionId,
    this.hrvSnapshot,
    this.growthBadge,
    this.rejected = false,
    this.lensRefreshCount = 0,
  })  : id = id ?? const Uuid().v4(),
        startedAt = startedAt ?? DateTime.now();

  InteractionSession copyWith({
    ABCRecord? abcRecord,
    List<LensCard>? lensCards,
    String? selectedLensId,
    List<MicroAction>? microActions,
    String? selectedMicroActionId,
    HRVSnapshot? hrvSnapshot,
    GrowthBadge? growthBadge,
    bool? rejected,
    int? lensRefreshCount,
  }) {
    return InteractionSession(
      id: id,
      startedAt: startedAt,
      scenario: scenario,
      abcRecord: abcRecord ?? this.abcRecord,
      lensCards: lensCards ?? this.lensCards,
      selectedLensId: selectedLensId ?? this.selectedLensId,
      microActions: microActions ?? this.microActions,
      selectedMicroActionId: selectedMicroActionId ?? this.selectedMicroActionId,
      hrvSnapshot: hrvSnapshot ?? this.hrvSnapshot,
      growthBadge: growthBadge ?? this.growthBadge,
      rejected: rejected ?? this.rejected,
      lensRefreshCount: lensRefreshCount ?? this.lensRefreshCount,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'startedAt': startedAt.toIso8601String(),
        'scenario': scenario,
        'abcRecord': abcRecord?.toJson(),
        'lensCards': lensCards.map((e) => e.toJson()).toList(),
        'selectedLensId': selectedLensId,
        'microActions': microActions.map((e) => e.toJson()).toList(),
        'selectedMicroActionId': selectedMicroActionId,
        'hrvSnapshot': hrvSnapshot?.toJson(),
        'growthBadge': growthBadge?.toJson(),
        'rejected': rejected,
        'lensRefreshCount': lensRefreshCount,
      };

  factory InteractionSession.fromJson(Map<String, dynamic> json) => InteractionSession(
        id: json['id'],
        startedAt: DateTime.tryParse(json['startedAt'] ?? '') ?? DateTime.now(),
        scenario: json['scenario'] ?? 'default',
        abcRecord: json['abcRecord'] == null
            ? null
            : ABCRecord.fromJson(Map<String, dynamic>.from(json['abcRecord'])),
        lensCards: (json['lensCards'] as List? ?? [])
            .map((e) => LensCard.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        selectedLensId: json['selectedLensId'],
        microActions: (json['microActions'] as List? ?? [])
            .map((e) => MicroAction.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        selectedMicroActionId: json['selectedMicroActionId'],
        hrvSnapshot: json['hrvSnapshot'] == null
            ? null
            : HRVSnapshot.fromJson(Map<String, dynamic>.from(json['hrvSnapshot'])),
        growthBadge: json['growthBadge'] == null
            ? null
            : GrowthBadge.fromJson(Map<String, dynamic>.from(json['growthBadge'])),
        rejected: json['rejected'] ?? false,
        lensRefreshCount: json['lensRefreshCount'] ?? 0,
      );
}
