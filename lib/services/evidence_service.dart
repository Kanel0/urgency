import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:record/record.dart';

import '../models/evidence.dart';
import 'evidence_files.dart';

class EvidenceStartResult {
  const EvidenceStartResult({required this.started, this.mode, this.error});

  final bool started;
  final EvidenceMode? mode;
  final String? error;
}

class EvidenceService {
  final AudioRecorder _audio = AudioRecorder();
  CameraController? _camera;

  DateTime? _startedAt;
  EvidenceMode? _mode;
  bool _active = false;
  String? _lastError;

  bool get isActive => _active;

  EvidenceMode? get mode => _mode;

  String? get lastError => _lastError;

  Future<EvidenceStartResult> start(EvidenceMode preferred) async {
    if (_active) await stop();
    _startedAt = DateTime.now();
    _lastError = null;

    if (preferred == EvidenceMode.video) {
      final video = await _startVideo();
      if (video.started) return video;
      _lastError = video.error;
    }

    final audio = await _startAudio();
    if (audio.started) return audio;

    _lastError = audio.error ?? _lastError;
    _active = false;
    _mode = null;
    _startedAt = null;
    return EvidenceStartResult(started: false, error: _lastError);
  }

  Future<EvidenceStartResult> _startVideo() async {
    CameraController? controller;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        return const EvidenceStartResult(
          started: false,
          error: 'no-camera',
        );
      }
      final back = cameras
          .where((camera) => camera.lensDirection == CameraLensDirection.back)
          .toList();
      final description = back.isNotEmpty ? back.first : cameras.first;
      controller = CameraController(
        description,
        ResolutionPreset.high,
        enableAudio: true,
      );
      await controller.initialize();
      await controller.startVideoRecording();
      _camera = controller;
      _mode = EvidenceMode.video;
      _active = true;
      return const EvidenceStartResult(
        started: true,
        mode: EvidenceMode.video,
      );
    } catch (error) {
      try {
        await controller?.dispose();
      } catch (_) {}
      return EvidenceStartResult(started: false, error: error.toString());
    }
  }

  Future<EvidenceStartResult> _startAudio() async {
    try {
      final granted = await _audio.hasPermission();
      if (!granted) {
        return const EvidenceStartResult(
          started: false,
          error: 'permission-denied',
        );
      }
      final path = await buildEvidencePath('m4a');
      await _audio.start(
        RecordConfig(
          encoder: kIsWeb ? AudioEncoder.opus : AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
          numChannels: 1,
        ),
        path: path,
      );
      _mode = EvidenceMode.audio;
      _active = true;
      return const EvidenceStartResult(
        started: true,
        mode: EvidenceMode.audio,
      );
    } catch (error) {
      return EvidenceStartResult(started: false, error: error.toString());
    }
  }

  Future<Evidence?> stop() async {
    if (!_active) return null;
    final startedAt = _startedAt ?? DateTime.now();
    final mode = _mode ?? EvidenceMode.audio;
    String? path;
    var size = 0;
    String? error;

    if (mode == EvidenceMode.video && _camera != null) {
      try {
        final file = await _camera!.stopVideoRecording();
        path = file.path;
        size = await file.length();
      } catch (exception) {
        error = exception.toString();
      }
      try {
        await _camera!.dispose();
      } catch (_) {}
      _camera = null;
    } else {
      try {
        path = await _audio.stop();
        if (path != null) size = await evidenceFileSize(path);
      } catch (exception) {
        error = exception.toString();
      }
    }

    final endedAt = DateTime.now();
    _active = false;
    _mode = null;
    _startedAt = null;
    _lastError = error;

    return Evidence(
      id: 'EV-${endedAt.millisecondsSinceEpoch}',
      mode: mode,
      startedAt: startedAt,
      endedAt: endedAt,
      path: path,
      sizeBytes: size,
      durationSeconds: endedAt.difference(startedAt).inSeconds,
      status: path == null ? EvidenceStatus.failed : EvidenceStatus.completed,
      error: error,
    );
  }

  Future<bool> preparePermissions({bool video = true}) async {
    var audioOk = false;
    try {
      audioOk = await _audio.hasPermission();
    } catch (_) {}

    var videoOk = true;
    if (video) {
      try {
        final cameras = await availableCameras();
        if (cameras.isEmpty) {
          videoOk = false;
        } else {
          final controller = CameraController(
            cameras.first,
            ResolutionPreset.low,
            enableAudio: false,
          );
          await controller.initialize();
          await controller.dispose();
        }
      } catch (_) {
        videoOk = false;
      }
    }
    return audioOk && videoOk;
  }

  Future<void> dispose() async {
    final camera = _camera;
    _camera = null;
    if (camera != null) {
      try {
        if (camera.value.isRecordingVideo) {
          await camera.stopVideoRecording();
        }
      } catch (_) {}
      try {
        await camera.dispose();
      } catch (_) {}
    }
    try {
      if (await _audio.isRecording()) {
        await _audio.stop();
      }
    } catch (_) {}
    try {
      await _audio.dispose();
    } catch (_) {}
    _active = false;
    _mode = null;
    _startedAt = null;
  }
}
