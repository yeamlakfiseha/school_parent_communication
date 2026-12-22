import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/core/firebase/firebase_failure.dart';
import 'package:parentlink/core/firebase/firestore_collections.dart';
import 'package:parentlink/features/auth/presentation/auth_controller.dart';
import 'package:parentlink/features/messaging/data/firebase_messaging_repository.dart';
import 'package:parentlink/features/messaging/data/firestore_messaging_datasource.dart';
import 'package:parentlink/features/messaging/domain/conversation.dart';
import 'package:parentlink/features/messaging/presentation/messaging_controller.dart';

void main() {
  group('Messaging states via FirebaseMessagingRepository', () {
    test('returns empty list when user has no conversations (empty state)', () async {
      final firestore = FakeFirebaseFirestore();
      final repo = FirebaseMessagingRepository(
        dataSource: FirestoreMessagingDataSource(firestore: firestore),
      );

      final conversations = await repo.getConversationsForUser('parent-empty');
      expect(conversations, isEmpty);

      final container = ProviderContainer(
        overrides: [
          useFirebaseProvider.overrideWithValue(true),
          currentMessagingUserIdProvider.overrideWithValue('parent-empty'),
          firebaseMessagingRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);

      // Initial state before async load completes (loading state starts empty).
      expect(container.read(messagingControllerProvider), isEmpty);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(container.read(messagingControllerProvider), isEmpty);
    });

    test('rejects sending an empty/whitespace-only message (error path)', () async {
      final firestore = FakeFirebaseFirestore();
      final repo = FirebaseMessagingRepository(
        dataSource: FirestoreMessagingDataSource(firestore: firestore),
      );

      await expectLater(
        repo.sendMessage(
          conversationId: 'c1',
          senderId: 'p1',
          receiverId: 't1',
          content: '   ',
        ),
        throwsA(
          isA<FirebaseFailure>().having(
            (e) => e.kind,
            'kind',
            FirebaseFailureKind.invalidData,
          ),
        ),
      );
    });

    test('loads conversations, sends messages optimistically, and syncs', () async {
      final firestore = FakeFirebaseFirestore();
      await firestore
          .collection(FirestoreCollections.conversations)
          .doc('c1')
          .set({
            'parentId': 'p1',
            'parentName': 'Abebe',
            'teacherId': 't1',
            'teacherName': 'Ms. Selam',
            'studentId': 's1',
            'studentName': 'Hanna',
          });

      final repo = FirebaseMessagingRepository(
        dataSource: FirestoreMessagingDataSource(firestore: firestore),
      );
      final container = ProviderContainer(
        overrides: [
          useFirebaseProvider.overrideWithValue(true),
          currentMessagingUserIdProvider.overrideWithValue('p1'),
          firebaseMessagingRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);

      container.read(messagingControllerProvider);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(container.read(messagingControllerProvider), hasLength(1));
      expect(
        container.read(messagingControllerProvider).first.messages,
        isEmpty,
      );

      final accepted = container
          .read(messagingControllerProvider.notifier)
          .sendMessage(conversationId: 'c1', content: 'Good morning!');
      expect(accepted, isTrue);
      // Empty content is rejected by controller too.
      final rejected = container
          .read(messagingControllerProvider.notifier)
          .sendMessage(conversationId: 'c1', content: '   ');
      expect(rejected, isFalse);

      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      final messages = container.read(messagingControllerProvider).first.messages;
      expect(messages, hasLength(1));
      expect(messages.first.content, 'Good morning!');
      expect(container.read(messagingStatusProvider).hasLoaded, isTrue);
      expect(container.read(messagingStatusProvider).hasError, isFalse);
    });

    test('exposes explicit error state and recovers on retry', () async {
      final repo = _FlakyMessagingRepository();
      final container = ProviderContainer(
        overrides: [
          useFirebaseProvider.overrideWithValue(true),
          currentMessagingUserIdProvider.overrideWithValue('p1'),
          firebaseMessagingRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);

      container.read(messagingControllerProvider);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      final failedStatus = container.read(messagingStatusProvider);
      expect(failedStatus.hasError, isTrue);
      expect(failedStatus.isLoading, isFalse);

      repo.shouldFail = false;
      await container.read(messagingControllerProvider.notifier).retry();
      final recoveredStatus = container.read(messagingStatusProvider);
      expect(recoveredStatus.hasError, isFalse);
      expect(recoveredStatus.hasLoaded, isTrue);
    });
  });
}

class _FlakyMessagingRepository extends FirebaseMessagingRepository {
  _FlakyMessagingRepository()
    : super(dataSource: FirestoreMessagingDataSource(firestore: FakeFirebaseFirestore()));

  bool shouldFail = true;

  @override
  Future<List<Conversation>> getConversationsForUser(String userId) async {
    if (shouldFail) {
      throw const FirebaseFailure(
        FirebaseFailureKind.unavailable,
        'Messaging service temporarily unavailable.',
        canRetry: true,
      );
    }
    return const [];
  }
}
