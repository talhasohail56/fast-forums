// Group roll numbers: 22K-4265, 22K-4539, 21K-3966, 20K-1069
import 'package:cloud_firestore/cloud_firestore.dart';

import 'models/forum_user.dart';
import 'models/reply.dart';
import 'models/topic.dart';

class ForumsDbFailure implements Exception {
  ForumsDbFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

class ForumsDbRepository {
  ForumsDbRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static const _topicsPath = 'topics';
  static const _repliesPath = 'replies';

  CollectionReference<Map<String, dynamic>> get _topics =>
      _db.collection(_topicsPath);

  Stream<List<Topic>> watchTopics() {
    return _topics
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(Topic.fromDoc).toList());
  }

  Stream<List<Reply>> watchReplies(String topicId) {
    return _topics
        .doc(topicId)
        .collection(_repliesPath)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((s) => s.docs.map((d) => Reply.fromDoc(topicId, d)).toList());
  }

  Future<String> createTopic({
    required String title,
    required String body,
    required ForumUser author,
  }) async {
    try {
      final ref = await _topics.add({
        'title': title.trim(),
        'body': body.trim(),
        'authorId': author.id,
        'authorName': author.authorName,
        'createdAt': FieldValue.serverTimestamp(),
        'replyCount': 0,
      });
      return ref.id;
    } catch (e) {
      throw ForumsDbFailure('Could not create topic: $e');
    }
  }

  Future<void> addReply({
    required String topicId,
    required String body,
    required ForumUser author,
  }) async {
    try {
      final topicRef = _topics.doc(topicId);
      final replyRef = topicRef.collection(_repliesPath).doc();
      final batch = _db.batch();
      batch.set(replyRef, {
        'body': body.trim(),
        'authorId': author.id,
        'authorName': author.authorName,
        'createdAt': FieldValue.serverTimestamp(),
      });
      batch.update(topicRef, {'replyCount': FieldValue.increment(1)});
      await batch.commit();
    } catch (e) {
      throw ForumsDbFailure('Could not post reply: $e');
    }
  }
}
