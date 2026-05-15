// Group roll numbers: 22K-4265, 22K-4539, 21K-3966, 20K-1069
import 'package:flutter_test/flutter_test.dart';
import 'package:forums_repository/forums_repository.dart';

void main() {
  test('ForumUser.empty is empty; non-empty user derives authorName from email',
      () {
    expect(ForumUser.empty.isEmpty, isTrue);
    const u = ForumUser(id: '1', email: 'alice@test.com');
    expect(u.isEmpty, isFalse);
    expect(u.authorName, 'alice');
  });

  test('displayName takes precedence over email-derived authorName', () {
    const u = ForumUser(
      id: '1',
      email: 'alice@test.com',
      displayName: 'Alice Wonderland',
    );
    expect(u.authorName, 'Alice Wonderland');
  });
}
