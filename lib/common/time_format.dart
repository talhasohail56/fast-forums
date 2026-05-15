// Group roll numbers: 22K-4265, 22K-4539, 21K-3966, 20K-1069
import 'package:intl/intl.dart';

String formatPostedAt(DateTime dt) {
  final now = DateTime.now();
  final diff = now.difference(dt);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return DateFormat('d MMM y, h:mm a').format(dt);
}
