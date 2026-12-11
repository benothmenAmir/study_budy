const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// "Edited …" label for a note tile (AC6). A null date means the edit is
/// still waiting for its server timestamp, i.e. it just happened.
String editedLabel(DateTime? updatedAt, {required DateTime now}) {
  if (updatedAt == null) return 'Edited just now';
  final local = updatedAt.toLocal();
  final diff = now.difference(local);
  if (diff.inMinutes < 1) return 'Edited just now';
  if (diff.inHours < 1) return 'Edited ${diff.inMinutes}m ago';
  if (diff.inHours < 24) return 'Edited ${diff.inHours}h ago';
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(local.year, local.month, local.day);
  if (today.difference(day).inDays == 1) return 'Edited yesterday';
  final date = '${local.day} ${_months[local.month - 1]}';
  return local.year == now.year ? 'Edited $date' : 'Edited $date ${local.year}';
}
