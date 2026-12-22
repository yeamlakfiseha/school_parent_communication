import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/firestore_collections.dart';
import '../../auth/domain/user.dart';
import '../domain/chat_message.dart';
import '../domain/conversation.dart';

/// Reads and writes parent-teacher messaging threads in Cloud Firestore.
class FirestoreMessagingDataSource {
  FirestoreMessagingDataSource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<List<Conversation>> fetchConversationsForUser(String userId) async {
    final parentQuery = _firestore
        .collection(FirestoreCollections.conversations)
        .where('parentId', isEqualTo: userId)
        .get();
    final teacherQuery = _firestore
        .collection(FirestoreCollections.conversations)
        .where('teacherId', isEqualTo: userId)
        .get();

    final snapshots = await Future.wait([parentQuery, teacherQuery]);
    final docsById = <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};
    for (final snap in snapshots) {
      for (final doc in snap.docs) {
        docsById[doc.id] = doc;
      }
    }

    final conversations = <Conversation>[];
    for (final doc in docsById.values) {
      final data = doc.data();
      final parentId = data['parentId'] as String? ?? '';
      final teacherId = data['teacherId'] as String? ?? '';
      final studentId = data['studentId'] as String? ?? '';

      final userDocs = await Future.wait([
        _loadParticipant(
          parentId,
          currentUserId: userId,
          embeddedName: data['parentName'] as String?,
          embeddedEmail: data['parentEmail'] as String?,
          fallbackRole: UserRole.parent,
        ),
        _loadParticipant(
          teacherId,
          currentUserId: userId,
          embeddedName: data['teacherName'] as String?,
          embeddedEmail: data['teacherEmail'] as String?,
          fallbackRole: UserRole.teacher,
        ),
      ]);

      final messagesSnap = await _firestore
          .collection(FirestoreCollections.conversations)
          .doc(doc.id)
          .collection(FirestoreCollections.messages)
          .orderBy('createdAt')
          .get();

      final messages = messagesSnap.docs.map((msgDoc) {
        final msg = normalizeFirestoreDoc(
          msgDoc.id,
          msgDoc.data(),
          timestampFields: const ['createdAt'],
        );
        return ChatMessage(
          id: msg['id'] as String,
          conversationId: msg['conversationId'] as String? ?? doc.id,
          senderId: msg['senderId'] as String,
          receiverId: msg['receiverId'] as String,
          content: msg['content'] as String,
          isRead: msg['isRead'] as bool? ?? false,
          createdAt: DateTime.parse(msg['createdAt'] as String),
        );
      }).toList(growable: false);

      conversations.add(
        Conversation(
          id: doc.id,
          parentId: parentId,
          teacherId: teacherId,
          studentId: studentId,
          studentName: data['studentName'] as String?,
          parent: userDocs[0],
          teacher: userDocs[1],
          messages: messages,
        ),
      );
    }

    conversations.sort((a, b) {
      final aTime = a.lastMessageTime ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bTime = b.lastMessageTime ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bTime.compareTo(aTime);
    });
    return conversations;
  }

  Future<ChatMessage> sendMessage({
    required String conversationId,
    required String senderId,
    required String receiverId,
    required String content,
    DateTime? createdAt,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) {
      throw const FormatException('Message content cannot be empty.');
    }
    final sentAt = (createdAt ?? DateTime.now()).toUtc();
    final messageRef = _firestore
        .collection(FirestoreCollections.conversations)
        .doc(conversationId)
        .collection(FirestoreCollections.messages)
        .doc();

    await messageRef.set({
      'id': messageRef.id,
      'conversationId': conversationId,
      'senderId': senderId,
      'receiverId': receiverId,
      'content': trimmed,
      'isRead': false,
      'createdAt': Timestamp.fromDate(sentAt),
    });

    await _firestore
        .collection(FirestoreCollections.conversations)
        .doc(conversationId)
        .set({
          'lastMessageAt': Timestamp.fromDate(sentAt),
          'lastMessagePreview': trimmed,
        }, SetOptions(merge: true));

    return ChatMessage(
      id: messageRef.id,
      conversationId: conversationId,
      senderId: senderId,
      receiverId: receiverId,
      content: trimmed,
      isRead: false,
      createdAt: sentAt,
    );
  }

  Future<void> markAsRead({
    required String conversationId,
    required String readerId,
  }) async {
    final unreadSnap = await _firestore
        .collection(FirestoreCollections.conversations)
        .doc(conversationId)
        .collection(FirestoreCollections.messages)
        .where('receiverId', isEqualTo: readerId)
        .where('isRead', isEqualTo: false)
        .get();

    if (unreadSnap.docs.isEmpty) return;

    final batch = _firestore.batch();
    for (final doc in unreadSnap.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  Future<User> _loadParticipant(
    String userId, {
    required String currentUserId,
    required String? embeddedName,
    required String? embeddedEmail,
    required UserRole fallbackRole,
  }) async {
    if (userId.isEmpty) {
      return User(id: '', name: 'Unknown', email: '', role: fallbackRole);
    }

    // Only read /users/{uid} for the signed-in user's own profile (which
    // /users rules always permit). Counterpart display metadata is stored on
    // the conversation document so parents and teachers never hit
    // permission-denied reading another user's private /users profile.
    if (userId == currentUserId) {
      try {
        final doc = await _firestore
            .collection(FirestoreCollections.users)
            .doc(userId)
            .get();
        final data = doc.data();
        if (doc.exists && data != null) {
          final normalized = Map<String, dynamic>.from(data);
          normalized['id'] ??= doc.id;
          return User.fromJson(normalized);
        }
      } on FirebaseException catch (error) {
        if (error.code != 'permission-denied') rethrow;
      }
    }

    return User(
      id: userId,
      name: (embeddedName != null && embeddedName.trim().isNotEmpty)
          ? embeddedName
          : userId,
      email: embeddedEmail ?? '',
      role: fallbackRole,
    );
  }
}
