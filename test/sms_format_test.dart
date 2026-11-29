import 'package:flutter_test/flutter_test.dart';
import 'package:signal/models/alert.dart';
import 'package:signal/models/danger_type.dart';
import 'package:signal/models/profile.dart';
import 'package:signal/services/sms_service.dart';

void main() {
  const profile = Profile(
    name: 'R. Andriamalala',
    phone: '+261 34 12 345 67',
    address: 'Lot II M 45, Ivandry',
    verified: true,
    pin: '1234',
    emitterId: 'EM-4567',
  );

  Alert alert(DangerType type, {String id = 'A-2417'}) {
    return Alert(
      id: id,
      type: type,
      status: AlertStatus.sending,
      createdAt: DateTime(2026, 11, 28, 14, 5),
      latitude: -18.8792,
      longitude: 47.5079,
      accuracy: 8,
    );
  }

  test('le SMS respecte le format compact du cahier des charges', () {
    final sms = buildAlertSms(alert(DangerType.agression), profile);
    expect(
      sms,
      'SIGNAL|A2417|AGR|-18.8792,47.5079|14:05|EM-4567',
    );
  });

  test('le code type dépend du danger', () {
    expect(buildAlertSms(alert(DangerType.cambriolage), profile), contains('|CAM|'));
    expect(
      buildAlertSms(alert(DangerType.violenceConjugale), profile),
      contains('|VIO|'),
    );
    expect(buildAlertSms(alert(DangerType.accident), profile), contains('|ACC|'));
    expect(buildAlertSms(alert(DangerType.autre), profile), contains('|AUT|'));
  });

  test('le SMS tient dans un seul message', () {
    for (final type in DangerType.values) {
      expect(buildAlertSms(alert(type), profile).length, lessThan(160));
    }
  });

  test('le numéro court de la police est le 117', () {
    expect(kPoliceShortNumber, '117');
  });
}
