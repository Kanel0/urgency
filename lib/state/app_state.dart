import 'dart:async';

import 'package:flutter/foundation.dart';

import '../l10n/strings.dart';
import '../models/alert.dart';
import '../models/danger_type.dart';
import '../models/evidence.dart';
import '../models/profile.dart';
import '../models/trusted_contact.dart';
import '../services/evidence_files.dart';
import '../services/location_service.dart';
import '../services/sms_service.dart';
import '../services/storage_service.dart';

class AppState extends ChangeNotifier {
  AppState._(this._storage, this._location, this._sms);

  static Future<AppState> load() async {
    final storage = await StorageService.open();
    final state = AppState._(
      storage,
      DemoLocationService(),
      const DemoSmsService(),
    );
    state.profile = storage.loadProfile() ?? Profile.empty();
    state.contacts = storage.loadContacts();
    state.alerts = storage.loadAlerts();
    state.language = storage.loadLanguage();
    state.discreetMode = storage.loadDiscreet();
    state.networkAvailable = storage.loadNetwork();
    state.reduceMotion = storage.loadReduceMotion();
    state._alertSeq = storage.loadAlertSeq();
    state.evidence = storage.loadEvidence();
    state.evidenceMode = storage.loadEvidenceMode();
    state.evidenceEnabled = storage.loadEvidenceEnabled();
    state.evidenceAutoStart = storage.loadEvidenceAutoStart();

    var interrupted = false;
    for (final item in state.evidence) {
      if (item.status == EvidenceStatus.recording) {
        item.status = EvidenceStatus.interrupted;
        interrupted = true;
      }
    }
    if (interrupted) unawaited(storage.saveEvidence(state.evidence));
    return state;
  }

  final StorageService _storage;
  final LocationService _location;
  final DemoSmsService _sms;

  Profile profile = Profile.empty();
  List<TrustedContact> contacts = [];
  List<Alert> alerts = [];
  AppLanguage language = AppLanguage.fr;
  bool discreetMode = false;
  bool networkAvailable = true;
  bool reduceMotion = false;
  List<Evidence> evidence = [];
  EvidenceMode evidenceMode = EvidenceMode.video;
  bool evidenceEnabled = true;
  bool evidenceAutoStart = true;
  int _alertSeq = 2417;
  String? currentAlertId;

  L10n get l10n => L10n(language);

  String t(String key) => l10n.t(key);

  bool get onboarded => profile.isComplete;

  Alert? get currentAlert {
    final id = currentAlertId;
    if (id == null) return null;
    return alertById(id);
  }

  Alert? alertById(String id) {
    for (final alert in alerts) {
      if (alert.id == id) return alert;
    }
    return null;
  }

  List<Alert> get activeAlerts =>
      alerts.where((alert) => alert.status.isActive).toList();

  List<Alert> get historyAlerts {
    final list = [...alerts];
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  int get queuedCount =>
      alerts.where((alert) => alert.status == AlertStatus.queued).length;

  List<Evidence> get evidenceSorted {
    final list = [...evidence];
    list.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return list;
  }

  Future<void> addEvidence(Evidence item) async {
    evidence = [item, ...evidence];
    notifyListeners();
    await _storage.saveEvidence(evidence);
  }

  Future<void> removeEvidence(String id) async {
    final index = evidence.indexWhere((item) => item.id == id);
    if (index < 0) return;
    await deleteEvidenceFile(evidence[index].path);
    evidence = [...evidence]..removeAt(index);
    notifyListeners();
    await _storage.saveEvidence(evidence);
  }

  Future<void> setEvidenceMode(EvidenceMode value) async {
    evidenceMode = value;
    notifyListeners();
    await _storage.saveEvidenceMode(value);
  }

  Future<void> setEvidenceEnabled(bool value) async {
    evidenceEnabled = value;
    notifyListeners();
    await _storage.saveEvidenceEnabled(value);
  }

  Future<void> setEvidenceAutoStart(bool value) async {
    evidenceAutoStart = value;
    notifyListeners();
    await _storage.saveEvidenceAutoStart(value);
  }

  Future<void> setLanguage(AppLanguage value) async {
    language = value;
    notifyListeners();
    await _storage.saveLanguage(value);
  }

  Future<void> setDiscreetMode(bool value) async {
    discreetMode = value;
    notifyListeners();
    await _storage.saveDiscreet(value);
  }

  Future<void> setReduceMotion(bool value) async {
    reduceMotion = value;
    notifyListeners();
    await _storage.saveReduceMotion(value);
  }

  Future<void> setNetwork(bool value) async {
    networkAvailable = value;
    notifyListeners();
    await _storage.saveNetwork(value);
    if (value) {
      for (final alert in alerts
          .where((alert) => alert.status == AlertStatus.queued)
          .toList()) {
        unawaited(retryAlert(alert.id));
      }
    }
  }

  Future<void> saveProfile({
    required String name,
    required String phone,
    required String address,
    bool? verified,
  }) async {
    profile = profile.copyWith(
      name: name,
      phone: phone,
      address: address,
      verified: verified ?? profile.verified,
    );
    notifyListeners();
    await _storage.saveProfile(profile);
  }

  Future<void> completeOnboarding({
    required String name,
    required String phone,
    required String address,
  }) async {
    profile = profile.copyWith(
      name: name,
      phone: phone,
      address: address,
      verified: true,
      emitterId: _emitterIdFor(phone),
    );
    notifyListeners();
    await _storage.saveProfile(profile);
  }

  Future<void> seedDemoProfile() async {
    profile = const Profile(
      name: 'R. Andriamalala',
      phone: '+261 34 12 345 67',
      address: 'Lot II M 45, Ivandry',
      verified: true,
      pin: '1234',
      emitterId: 'EM-4567',
    );
    notifyListeners();
    await _storage.saveProfile(profile);
  }

  Future<void> changePin(String pin) async {
    profile = profile.copyWith(pin: pin);
    notifyListeners();
    await _storage.saveProfile(profile);
  }

  String _emitterIdFor(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    final suffix = digits.length >= 4
        ? digits.substring(digits.length - 4)
        : '0421';
    return 'EM-$suffix';
  }

  Future<void> addContact(TrustedContact contact) async {
    if (contacts.length >= 5) return;
    contacts = [...contacts, contact];
    notifyListeners();
    await _storage.saveContacts(contacts);
  }

  Future<void> removeContact(int index) async {
    if (index < 0 || index >= contacts.length) return;
    contacts = [...contacts]..removeAt(index);
    notifyListeners();
    await _storage.saveContacts(contacts);
  }

  Alert createAlert(DangerType type) {
    final alert = Alert(
      id: 'A-${_alertSeq++}',
      type: type,
      status: AlertStatus.sending,
      createdAt: DateTime.now(),
      address: profile.address,
    );
    alerts = [alert, ...alerts];
    currentAlertId = alert.id;
    notifyListeners();
    unawaited(_storage.saveAlertSeq(_alertSeq));
    unawaited(_processAlert(alert));
    return alert;
  }

  Future<void> _processAlert(Alert alert) async {
    final position = await _location.currentPosition();
    if (!alerts.contains(alert)) return;
    alert.latitude = position.latitude;
    alert.longitude = position.longitude;
    alert.accuracy = position.accuracy;
    alert.updates.add(
      AlertUpdate(
        time: DateTime.now(),
        latitude: position.latitude,
        longitude: position.longitude,
        accuracy: position.accuracy,
      ),
    );
    notifyListeners();

    final message = buildAlertSms(alert, profile);
    final result = await _sms.send(
      to: kPoliceShortNumber,
      message: message,
      online: networkAvailable,
    );

    if (!alerts.contains(alert)) return;

    if (result.delivered) {
      alert.status = AlertStatus.sent;
      alert.sms.add(
        SmsEvent(
          time: DateTime.now(),
          direction: SmsDirection.outgoing,
          status: SmsStatus.sent,
          text: message,
        ),
      );
      notifyListeners();
      unawaited(_storage.saveAlerts(alerts));
      _scheduleAcknowledgement(alert);
    } else {
      alert.status = AlertStatus.queued;
      alert.sms.add(
        SmsEvent(
          time: DateTime.now(),
          direction: SmsDirection.outgoing,
          status: SmsStatus.queued,
          text: message,
        ),
      );
      notifyListeners();
      unawaited(_storage.saveAlerts(alerts));
    }
  }

  void _scheduleAcknowledgement(Alert alert) {
    Timer(const Duration(seconds: 5), () {
      if (!alerts.contains(alert) || alert.status != AlertStatus.sent) return;
      alert.status = AlertStatus.acknowledged;
      alert.acknowledgedAt = DateTime.now();
      alert.sms.add(
        SmsEvent(
          time: DateTime.now(),
          direction: SmsDirection.incoming,
          status: SmsStatus.received,
          text: t('ack_message'),
        ),
      );
      notifyListeners();
      unawaited(_storage.saveAlerts(alerts));
      _schedulePatrol(alert);
    });
  }

  void _schedulePatrol(Alert alert) {
    Timer(const Duration(seconds: 8), () {
      if (!alerts.contains(alert) || alert.status != AlertStatus.acknowledged) {
        return;
      }
      alert.status = AlertStatus.inProgress;
      alert.patrol = 'P-12';
      alert.sms.add(
        SmsEvent(
          time: DateTime.now(),
          direction: SmsDirection.incoming,
          status: SmsStatus.received,
          text: t('patrol_message'),
        ),
      );
      notifyListeners();
      unawaited(_storage.saveAlerts(alerts));
    });
  }

  Future<void> refreshPosition(String alertId) async {
    final alert = alertById(alertId);
    if (alert == null || alert.status.isClosed) return;
    final position = await _location.currentPosition();
    alert.latitude = position.latitude;
    alert.longitude = position.longitude;
    alert.accuracy = position.accuracy;
    alert.updates.add(
      AlertUpdate(
        time: DateTime.now(),
        latitude: position.latitude,
        longitude: position.longitude,
        accuracy: position.accuracy,
      ),
    );
    alert.sms.add(
      SmsEvent(
        time: DateTime.now(),
        direction: SmsDirection.outgoing,
        status: networkAvailable ? SmsStatus.sent : SmsStatus.queued,
        text:
            'SIGNAL MAJ ${alert.shortId}: '
            '${position.latitude.toStringAsFixed(4)},'
            '${position.longitude.toStringAsFixed(4)}',
      ),
    );
    notifyListeners();
    await _storage.saveAlerts(alerts);
  }

  Future<void> retryAlert(String alertId) async {
    final alert = alertById(alertId);
    if (alert == null || alert.status != AlertStatus.queued) return;
    final message = alert.lastOutgoing?.text;
    if (message == null) return;
    alert.status = AlertStatus.sending;
    notifyListeners();
    final result = await _sms.send(
      to: kPoliceShortNumber,
      message: message,
      online: networkAvailable,
    );
    if (!alerts.contains(alert)) return;
    if (result.delivered) {
      alert.status = AlertStatus.sent;
      alert.lastOutgoing?.status = SmsStatus.sent;
      notifyListeners();
      unawaited(_storage.saveAlerts(alerts));
      _scheduleAcknowledgement(alert);
    } else {
      alert.status = AlertStatus.queued;
      notifyListeners();
      unawaited(_storage.saveAlerts(alerts));
    }
  }

  bool cancelAlert(String alertId, String pin) {
    final alert = alertById(alertId);
    if (alert == null) return false;
    if (pin != profile.pin) return false;
    alert.status = AlertStatus.cancelled;
    alert.sms.add(
      SmsEvent(
        time: DateTime.now(),
        direction: SmsDirection.outgoing,
        status: SmsStatus.sent,
        text: 'SIGNAL ANNUL ${alert.shortId}',
      ),
    );
    if (currentAlertId == alertId) currentAlertId = null;
    notifyListeners();
    unawaited(_storage.saveAlerts(alerts));
    return true;
  }

  Future<void> resetAll() async {
    for (final item in evidence) {
      await deleteEvidenceFile(item.path);
    }
    await _storage.clear();
    profile = Profile.empty();
    contacts = [];
    alerts = [];
    evidence = [];
    language = AppLanguage.fr;
    discreetMode = false;
    networkAvailable = true;
    reduceMotion = false;
    evidenceMode = EvidenceMode.video;
    evidenceEnabled = true;
    evidenceAutoStart = true;
    _alertSeq = 2417;
    currentAlertId = null;
    notifyListeners();
  }
}
