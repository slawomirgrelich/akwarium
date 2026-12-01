int stableNotificationId(String scope, String reminderId) {
  final value = '$scope:$reminderId';
  var hash = 0x811c9dc5;
  for (final codeUnit in value.codeUnits) {
    hash = ((hash ^ codeUnit) * 0x01000193) & 0x7fffffff;
  }
  return hash == 0 ? 1 : hash;
}

String reminderCompletionId(String reminderId, DateTime scheduledDate) {
  final dateKey =
      '${scheduledDate.year.toString().padLeft(4, '0')}'
      '${scheduledDate.month.toString().padLeft(2, '0')}'
      '${scheduledDate.day.toString().padLeft(2, '0')}'
      '${scheduledDate.hour.toString().padLeft(2, '0')}'
      '${scheduledDate.minute.toString().padLeft(2, '0')}';
  return 'reminder-${stableNotificationId('journal', reminderId)}-$dateKey';
}

