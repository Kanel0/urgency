import '../models/alert.dart';
import '../models/danger_type.dart';
import '../models/profile.dart';
import '../utils/format.dart';

const String kPoliceShortNumber = '117';

String buildAlertSms(Alert alert, Profile profile) {
  final latitude = (alert.latitude ?? 0).toStringAsFixed(4);
  final longitude = (alert.longitude ?? 0).toStringAsFixed(4);
  final time = formatClock(alert.createdAt);
  return 'SIGNAL|${alert.shortId}|${alert.type.smsCode}|'
      '$latitude,$longitude|$time|${profile.emitterId}';
}

class SmsResult {
  const SmsResult({required this.delivered, this.reason});

  final bool delivered;
  final String? reason;
}

class DemoSmsService {
  const DemoSmsService();

  Future<SmsResult> send({
    required String to,
    required String message,
    required bool online,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!online) {
      return const SmsResult(delivered: false, reason: 'no-network');
    }
    return const SmsResult(delivered: true);
  }
}
