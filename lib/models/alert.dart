import 'danger_type.dart';

enum AlertStatus { sending, queued, sent, acknowledged, inProgress, cancelled }

extension AlertStatusX on AlertStatus {
  String get labelKey => switch (this) {
    AlertStatus.sending => 'status_sending',
    AlertStatus.queued => 'status_queued',
    AlertStatus.sent => 'status_sent',
    AlertStatus.acknowledged => 'status_acknowledged',
    AlertStatus.inProgress => 'status_in_progress',
    AlertStatus.cancelled => 'status_cancelled',
  };

  bool get isClosed => this == AlertStatus.cancelled;

  bool get isActive => this != AlertStatus.cancelled;
}

enum SmsDirection { outgoing, incoming }

enum SmsStatus { queued, sent, received, failed }

class SmsEvent {
  SmsEvent({
    required this.time,
    required this.direction,
    required this.status,
    required this.text,
  });

  final DateTime time;
  final SmsDirection direction;
  SmsStatus status;
  final String text;

  Map<String, dynamic> toJson() => {
    'time': time.toIso8601String(),
    'direction': direction.name,
    'status': status.name,
    'text': text,
  };

  factory SmsEvent.fromJson(Map<String, dynamic> json) {
    return SmsEvent(
      time: DateTime.tryParse(json['time'] as String? ?? '') ?? DateTime.now(),
      direction: _enumByName(
        SmsDirection.values,
        json['direction'] as String?,
        SmsDirection.outgoing,
      ),
      status: _enumByName(
        SmsStatus.values,
        json['status'] as String?,
        SmsStatus.sent,
      ),
      text: json['text'] as String? ?? '',
    );
  }
}

class AlertUpdate {
  AlertUpdate({
    required this.time,
    required this.latitude,
    required this.longitude,
    required this.accuracy,
  });

  final DateTime time;
  final double latitude;
  final double longitude;
  final double accuracy;

  Map<String, dynamic> toJson() => {
    'time': time.toIso8601String(),
    'latitude': latitude,
    'longitude': longitude,
    'accuracy': accuracy,
  };

  factory AlertUpdate.fromJson(Map<String, dynamic> json) {
    return AlertUpdate(
      time: DateTime.tryParse(json['time'] as String? ?? '') ?? DateTime.now(),
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      accuracy: (json['accuracy'] as num?)?.toDouble() ?? 0,
    );
  }
}

class Alert {
  Alert({
    required this.id,
    required this.type,
    required this.status,
    required this.createdAt,
    this.address,
    this.latitude,
    this.longitude,
    this.accuracy,
    this.acknowledgedAt,
    this.patrol,
  });

  final String id;
  final DangerType type;
  AlertStatus status;
  final DateTime createdAt;
  String? address;
  double? latitude;
  double? longitude;
  double? accuracy;
  DateTime? acknowledgedAt;
  String? patrol;
  final List<SmsEvent> sms = [];
  final List<AlertUpdate> updates = [];

  String get shortId => id.replaceAll('-', '');

  bool get hasPosition => latitude != null && longitude != null;

  SmsEvent? get lastOutgoing {
    for (final event in sms.reversed) {
      if (event.direction == SmsDirection.outgoing) return event;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'status': status.name,
    'createdAt': createdAt.toIso8601String(),
    'address': address,
    'latitude': latitude,
    'longitude': longitude,
    'accuracy': accuracy,
    'acknowledgedAt': acknowledgedAt?.toIso8601String(),
    'patrol': patrol,
    'sms': sms.map((event) => event.toJson()).toList(),
    'updates': updates.map((update) => update.toJson()).toList(),
  };

  factory Alert.fromJson(Map<String, dynamic> json) {
    final alert = Alert(
      id: json['id'] as String? ?? 'A-0000',
      type: _enumByName(
        DangerType.values,
        json['type'] as String?,
        DangerType.autre,
      ),
      status: _enumByName(
        AlertStatus.values,
        json['status'] as String?,
        AlertStatus.cancelled,
      ),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      address: json['address'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      accuracy: (json['accuracy'] as num?)?.toDouble(),
      acknowledgedAt: json['acknowledgedAt'] == null
          ? null
          : DateTime.tryParse(json['acknowledgedAt'] as String),
      patrol: json['patrol'] as String?,
    );
    for (final event in (json['sms'] as List? ?? const [])) {
      alert.sms.add(SmsEvent.fromJson(event as Map<String, dynamic>));
    }
    for (final update in (json['updates'] as List? ?? const [])) {
      alert.updates.add(AlertUpdate.fromJson(update as Map<String, dynamic>));
    }
    return alert;
  }
}

T _enumByName<T extends Enum>(List<T> values, String? name, T fallback) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return fallback;
}
