# forums_repository

Local Flutter package for the FAST NUCES Forums app (Assignment #2). Wraps Firebase Auth + Cloud Firestore behind two thin repository classes so the rest of the app can depend on plain Dart objects and so the Firebase layer can be unit-tested with `mockito` stubs.

Group roll numbers: **22K-4265, 22K-4539, 21K-3966, 20K-1069**

## Exports

- `AuthRepository` — sign in, sign up, sign out, auth state stream
- `ForumsDbRepository` — `watchTopics`, `watchReplies(topicId)`, `createTopic`, `addReply`
- Models: `ForumUser`, `Topic`, `Reply`
- Errors: `AuthFailure`, `ForumsDbFailure`

## Tests

```bash
flutter pub get
dart run build_runner build       # only when test annotations change
flutter test
```

The Firestore tests mock `FirebaseFirestore`, `CollectionReference`, `DocumentReference` and `WriteBatch` so no network or emulator is needed.
