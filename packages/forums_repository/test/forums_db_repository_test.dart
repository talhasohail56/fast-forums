// Group roll numbers: 22K-4265, 22K-4539, 21K-3966, 20K-1069
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forums_repository/forums_repository.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'forums_db_repository_test.mocks.dart';

@GenerateMocks([
  FirebaseFirestore,
  CollectionReference,
  DocumentReference,
  WriteBatch,
])
void main() {
  late MockFirebaseFirestore db;
  late MockCollectionReference<Map<String, dynamic>> topicsColl;
  late ForumsDbRepository repo;

  setUp(() {
    db = MockFirebaseFirestore();
    topicsColl = MockCollectionReference<Map<String, dynamic>>();
    when(db.collection('topics')).thenReturn(topicsColl);
    repo = ForumsDbRepository(firestore: db);
  });

  const author = ForumUser(id: 'u1', email: 'alice@test.com');

  test('createTopic adds a document and returns its id', () async {
    final docRef = MockDocumentReference<Map<String, dynamic>>();
    when(docRef.id).thenReturn('topic-123');
    when(topicsColl.add(any)).thenAnswer((_) async => docRef);

    final id = await repo.createTopic(
      title: 'Hello world',
      body: 'first post',
      author: author,
    );

    expect(id, 'topic-123');
    final captured =
        verify(topicsColl.add(captureAny)).captured.single as Map<String, dynamic>;
    expect(captured['title'], 'Hello world');
    expect(captured['body'], 'first post');
    expect(captured['authorId'], 'u1');
    expect(captured['replyCount'], 0);
  });

  test('createTopic wraps Firestore errors in ForumsDbFailure', () async {
    when(topicsColl.add(any)).thenThrow(Exception('quota'));

    expect(
      () => repo.createTopic(title: 't', body: 'b', author: author),
      throwsA(isA<ForumsDbFailure>()),
    );
  });

  test('addReply writes reply and increments replyCount in a batch', () async {
    final topicDoc = MockDocumentReference<Map<String, dynamic>>();
    final repliesColl = MockCollectionReference<Map<String, dynamic>>();
    final newReplyDoc = MockDocumentReference<Map<String, dynamic>>();
    final batch = MockWriteBatch();

    when(topicsColl.doc('t1')).thenReturn(topicDoc);
    when(topicDoc.collection('replies')).thenReturn(repliesColl);
    when(repliesColl.doc()).thenReturn(newReplyDoc);
    when(db.batch()).thenReturn(batch);
    when(batch.commit()).thenAnswer((_) async {});

    await repo.addReply(topicId: 't1', body: 'me too', author: author);

    verify(batch.set(newReplyDoc, argThat(predicate<Map<String, dynamic>>((m) {
      return m['body'] == 'me too' && m['authorId'] == 'u1';
    })))).called(1);
    verify(batch.update(topicDoc, argThat(predicate<Map<String, dynamic>>((m) {
      return m.containsKey('replyCount');
    })))).called(1);
    verify(batch.commit()).called(1);
  });
}
