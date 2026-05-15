// Group roll numbers: 22K-4265, 22K-4539, 21K-3966, 20K-1069
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class Reply extends Equatable {
  const Reply({
    required this.id,
    required this.topicId,
    required this.body,
    required this.authorId,
    required this.authorName,
    required this.createdAt,
  });

  final String id;
  final String topicId;
  final String body;
  final String authorId;
  final String authorName;
  final DateTime createdAt;

  factory Reply.fromDoc(
    String topicId,
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    final ts = data['createdAt'];
    return Reply(
      id: doc.id,
      topicId: topicId,
      body: (data['body'] ?? '') as String,
      authorId: (data['authorId'] ?? '') as String,
      authorName: (data['authorName'] ?? 'Anonymous') as String,
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }

  Map<String, dynamic> toCreateMap() => {
        'body': body,
        'authorId': authorId,
        'authorName': authorName,
        'createdAt': FieldValue.serverTimestamp(),
      };

  @override
  List<Object?> get props =>
      [id, topicId, body, authorId, authorName, createdAt];
}
