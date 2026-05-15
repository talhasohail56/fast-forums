// Group roll numbers: 22K-4265, 22K-4539, 21K-3966, 20K-1069
import 'package:equatable/equatable.dart';

class ForumUser extends Equatable {
  const ForumUser({required this.id, required this.email, this.displayName});

  final String id;
  final String email;
  final String? displayName;

  static const empty = ForumUser(id: '', email: '');

  bool get isEmpty => this == ForumUser.empty;
  bool get isNotEmpty => !isEmpty;

  String get authorName {
    if (displayName != null && displayName!.trim().isNotEmpty) {
      return displayName!;
    }
    final at = email.indexOf('@');
    return at > 0 ? email.substring(0, at) : email;
  }

  @override
  List<Object?> get props => [id, email, displayName];
}
