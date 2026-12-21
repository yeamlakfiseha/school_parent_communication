import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/core/firebase/firestore_collections.dart';

void main() {
  final rules = File('firestore.rules').readAsStringSync();

  test('firestore.rules file exists and defines role-based rules', () {
    expect(rules, contains('service cloud.firestore'));
    expect(rules, contains('match /users/{userId}'));
    expect(rules, contains('match /students/{studentId}'));
    expect(rules, contains('match /grades/{recordId}'));
    expect(rules, contains('match /conversations/{conversationId}'));
    expect(rules, contains('request.auth != null'));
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
}
