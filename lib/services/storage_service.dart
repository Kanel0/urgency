import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/strings.dart';
import '../models/alert.dart';
import '../models/evidence.dart';
import '../models/profile.dart';
import '../models/trusted_contact.dart';

class StorageService {
  StorageService._(this._prefs);

  final SharedPreferences _prefs;

  static Future<StorageService> open() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService._(prefs);
  }

  static const _kProfile = 'signal.profile';
  static const _kContacts = 'signal.contacts';
  static const _kAlerts = 'signal.alerts';
  static const _kLanguage = 'signal.language';
  static const _kDiscreet = 'signal.discreet';
  static const _kNetwork = 'signal.network';
  static const _kReduceMotion = 'signal.reduceMotion';
  static const _kAlertSeq = 'signal.alertSeq';
  static const _kEvidence = 'signal.evidence';
  static const _kEvidenceMode = 'signal.evidenceMode';
  static const _kEvidenceEnabled = 'signal.evidenceEnabled';
  static const _kEvidenceAutoStart = 'signal.evidenceAutoStart';

  Profile? loadProfile() {
    final raw = _prefs.getString(_kProfile);
    if (raw == null) return null;
    try {
      return Profile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveProfile(Profile profile) =>
      _prefs.setString(_kProfile, jsonEncode(profile.toJson()));

  List<TrustedContact> loadContacts() {
    final raw = _prefs.getString(_kContacts);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((item) => TrustedContact.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveContacts(List<TrustedContact> contacts) => _prefs.setString(
    _kContacts,
    jsonEncode(contacts.map((contact) => contact.toJson()).toList()),
  );

  List<Alert> loadAlerts() {
    final raw = _prefs.getString(_kAlerts);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((item) => Alert.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveAlerts(List<Alert> alerts) => _prefs.setString(
    _kAlerts,
    jsonEncode(alerts.map((alert) => alert.toJson()).toList()),
  );

  AppLanguage loadLanguage() =>
      AppLanguageX.fromCode(_prefs.getString(_kLanguage));

  Future<void> saveLanguage(AppLanguage language) =>
      _prefs.setString(_kLanguage, language.code);

  bool loadDiscreet() => _prefs.getBool(_kDiscreet) ?? false;

  Future<void> saveDiscreet(bool value) => _prefs.setBool(_kDiscreet, value);

  bool loadNetwork() => _prefs.getBool(_kNetwork) ?? true;

  Future<void> saveNetwork(bool value) => _prefs.setBool(_kNetwork, value);

  bool loadReduceMotion() => _prefs.getBool(_kReduceMotion) ?? false;

  Future<void> saveReduceMotion(bool value) =>
      _prefs.setBool(_kReduceMotion, value);

  int loadAlertSeq() => _prefs.getInt(_kAlertSeq) ?? 2417;

  Future<void> saveAlertSeq(int value) => _prefs.setInt(_kAlertSeq, value);

  List<Evidence> loadEvidence() {
    final raw = _prefs.getString(_kEvidence);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((item) => Evidence.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveEvidence(List<Evidence> evidence) => _prefs.setString(
    _kEvidence,
    jsonEncode(evidence.map((item) => item.toJson()).toList()),
  );

  EvidenceMode loadEvidenceMode() =>
      _prefs.getString(_kEvidenceMode) == EvidenceMode.audio.name
      ? EvidenceMode.audio
      : EvidenceMode.video;

  Future<void> saveEvidenceMode(EvidenceMode mode) =>
      _prefs.setString(_kEvidenceMode, mode.name);

  bool loadEvidenceEnabled() => _prefs.getBool(_kEvidenceEnabled) ?? true;

  Future<void> saveEvidenceEnabled(bool value) =>
      _prefs.setBool(_kEvidenceEnabled, value);

  bool loadEvidenceAutoStart() =>
      _prefs.getBool(_kEvidenceAutoStart) ?? true;

  Future<void> saveEvidenceAutoStart(bool value) =>
      _prefs.setBool(_kEvidenceAutoStart, value);

  Future<void> clear() => _prefs.clear();
}
