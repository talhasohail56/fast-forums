// Group roll numbers: 22K-4265, 22K-4539, 21K-3966, 20K-1069
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class Topic extends Equatable {
  const Topic({
    required this.id,
    required this.title,
    required this.body,
    required this.authorId,
    required this.authorName,
    required this.createdAt,
    required this.replyCount,
  });

  final String id;
  final String title;
  final String body;
  final String authorId;
  final String authorName;
  final DateTime createdAt;
  final int replyCount;

  factory Topic.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    final ts = data['createdAt'];
    return Topic(
      id: doc.id,
      title: (data['title'] ?? '') as String,
      body: (data['body'] ?? '') as String,
      authorId: (data['authorId'] ?? '') as String,
      authorName: (data['authorName'] ?? 'Anonymous') as String,
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
      replyCount: (data['replyCount'] ?? 0) as int,
    );
  }

  Map<String, dynamic> toCreateMap() => {
        'title': title,
        'body': body,
        'authorId': authorId,
        'authorName': authorName,
        'createdAt': FieldValue.serverTimestamp(),
        'replyCount': 0,
      };

  @override
  List<Object?> get props =>
      [id, title, body, authorId, authorName, createdAt, replyCount];
}
