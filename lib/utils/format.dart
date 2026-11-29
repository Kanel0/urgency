String twoDigits(int value) => value.toString().padLeft(2, '0');

String formatClock(DateTime value) =>
    '${twoDigits(value.hour)}:${twoDigits(value.minute)}';

String formatDateTime(DateTime value) =>
    '${twoDigits(value.day)}/${twoDigits(value.month)} · ${formatClock(value)}';

String formatCoordinates(double? latitude, double? longitude) {
  if (latitude == null || longitude == null) return '—';
  return '${latitude.abs().toStringAsFixed(4)}° S · '
      '${longitude.abs().toStringAsFixed(4)}° E';
}

String formatAccuracy(double? accuracy) =>
    accuracy == null ? '—' : '± ${accuracy.toStringAsFixed(0)} m';
