enum EvidenceMode { video, audio }

enum EvidenceStatus { recording, completed, failed, interrupted }

extension EvidenceModeX on EvidenceMode {
  String get labelKey => this == EvidenceMode.video
      ? 'evidence_mode_video'
      : 'evidence_mode_audio';

  String get shortLabelKey => this == EvidenceMode.video
      ? 'evidence_mode_video_short'
      : 'evidence_mode_audio_short';

  String get extension => this == EvidenceMode.video ? 'mp4' : 'm4a';
}

extension EvidenceStatusX on EvidenceStatus {
  String get labelKey => switch (this) {
    EvidenceStatus.recording => 'evidence_recording',
    EvidenceStatus.completed => 'evidence_completed',
    EvidenceStatus.failed => 'evidence_failed',
    EvidenceStatus.interrupted => 'evidence_interrupted',
  };

  bool get isFinal => this != EvidenceStatus.recording;
}

class Evidence {
  Evidence({
    required this.id,
    required this.mode,
    required this.startedAt,
    this.endedAt,
    this.path,
    this.sizeBytes = 0,
    this.durationSeconds = 0,
    this.status = EvidenceStatus.recording,
    this.alertId,
    this.error,
  });

  final String id;
  final EvidenceMode mode;
  final DateTime startedAt;
  DateTime? endedAt;
  String? path;
  int sizeBytes;
  int durationSeconds;
  EvidenceStatus status;
  String? alertId;
  String? error;

  bool get isPlayable =>
      status == EvidenceStatus.completed && path != null && path!.isNotEmpty;

  Map<String, dynamic> toJson() => {
    'id': id,
    'mode': mode.name,
    'startedAt': startedAt.toIso8601String(),
    'endedAt': endedAt?.toIso8601String(),
    'path': path,
    'sizeBytes': sizeBytes,
    'durationSeconds': durationSeconds,
    'status': status.name,
    'alertId': alertId,
    'error': error,
  };

  factory Evidence.fromJson(Map<String, dynamic> json) {
    return Evidence(
      id: json['id'] as String? ?? 'EV-0',
      mode: _enumByName(
        EvidenceMode.values,
        json['mode'] as String?,
        EvidenceMode.video,
      ),
      startedAt:
          DateTime.tryParse(json['startedAt'] as String? ?? '') ??
          DateTime.now(),
      endedAt: json['endedAt'] == null
          ? null
          : DateTime.tryParse(json['endedAt'] as String),
      path: json['path'] as String?,
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
      status: _enumByName(
        EvidenceStatus.values,
        json['status'] as String?,
        EvidenceStatus.interrupted,
      ),
      alertId: json['alertId'] as String?,
      error: json['error'] as String?,
    );
  }
}

T _enumByName<T extends Enum>(List<T> values, String? name, T fallback) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return fallback;
}
