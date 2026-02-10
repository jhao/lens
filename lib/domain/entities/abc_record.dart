class ABCRecord {
  final String event;
  final String belief;
  final String consequence;

  const ABCRecord({
    required this.event,
    required this.belief,
    required this.consequence,
  });

  bool get isComplete => event.isNotEmpty && belief.isNotEmpty && consequence.isNotEmpty;

  Map<String, dynamic> toJson() => {
        'event': event,
        'belief': belief,
        'consequence': consequence,
      };

  factory ABCRecord.fromJson(Map<String, dynamic> json) => ABCRecord(
        event: json['event'] ?? '',
        belief: json['belief'] ?? '',
        consequence: json['consequence'] ?? '',
      );
}
