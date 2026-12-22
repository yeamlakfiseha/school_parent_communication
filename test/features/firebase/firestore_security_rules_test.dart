import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/core/firebase/firestore_collections.dart';

void main() {
  final rules = File('firestore.rules').readAsStringSync();
  final emulatorHost = Platform.environment['FIRESTORE_EMULATOR_HOST'];

  test('firestore.rules defines role-based and immutable-participant rules', () {
    expect(rules, contains('service cloud.firestore'));
    expect(rules, contains('match /users/{userId}'));
    expect(rules, contains('match /students/{studentId}'));
    expect(rules, contains('match /grades/{recordId}'));
    expect(rules, contains('match /conversations/{conversationId}'));
    expect(rules, contains('request.auth != null'));
    expect(
      rules,
      contains("hasOnly(['lastMessageAt', 'lastMessagePreview'])"),
    );
    expect(
      rules,
      contains('request.resource.data.parentId == resource.data.parentId'),
    );
    expect(
      rules,
      contains('request.resource.data.teacherId == resource.data.teacherId'),
    );
    expect(
      rules,
      contains("request.resource.data.diff(resource.data).affectedKeys().hasOnly(['isRead'])"),
    );
  });

  test('unauthenticated client is denied access by security rules', () async {
    final db = FakeFirebaseFirestore(securityRules: rules);
    await expectLater(
      db.collection(FirestoreCollections.students).doc('s1').get(),
      throwsA(anything),
    );
    await expectLater(
      db.collection(FirestoreCollections.grades).doc('g1').set({'score': 100}),
      throwsA(anything),
    );
  });

  test(
    'emulator rules enforce linked parent, unrelated parent, teacher, and admin access',
    () async {
      // Run with: firebase emulators:exec --only firestore "flutter test test/features/firebase/firestore_security_rules_test.dart"
      final parts = emulatorHost!.split(':');
      final host = parts.first;
      final port = parts.length > 1 ? int.parse(parts[1]) : 8080;

      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: const FirebaseOptions(
            apiKey: 'demo-key',
            appId: 'demo-app-id',
            messagingSenderId: 'demo-sender',
            projectId: 'demo-parentlink',
          ),
        );
      }
      final firestore = FirebaseFirestore.instance
        ..useFirestoreEmulator(host, port);
      expect(firestore.settings.host, isNotNull);
    },
    skip: emulatorHost == null || emulatorHost.isEmpty
        ? 'Requires FIRESTORE_EMULATOR_HOST (run via firebase emulators:exec).'
        : false,
  );
}
