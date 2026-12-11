import 'dart:async';
import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:study_budy_exam/core/error/failure.dart';

/// Maps any Firestore error to a user-readable [Failure].
Failure mapFirestoreError(Object error) {
  if (error is Failure) return error;
  if (error is FirebaseException) {
    return switch (error.code) {
      'unavailable' ||
      'network-request-failed' ||
      'deadline-exceeded' => const NetworkFailure('No connection. Try again.'),
      'permission-denied' ||
      'unauthenticated' => const AuthFailure('You need to sign in again.'),
      _ => const NetworkFailure('Something went wrong. Try again.'),
    };
  }
  return const NetworkFailure('Something went wrong. Try again.');
}

/// Firestore applies a write to the local cache at once and syncs it later;
/// the returned future only completes when the server acknowledges it, which
/// never happens offline. Writes are therefore not awaited: they are queued
/// by Firestore and show no error (spec F2 §7).
void queueWrite(Future<void> write) {
  unawaited(write.catchError((Object _) {}));
}

const signedOutFailure = AuthFailure('You need to sign in again.');

/// Parses every document, skipping (and logging the id of) any malformed one
/// so a single bad document never empties or breaks the whole list.
List<T> parseDocs<T>(
  Iterable<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  T Function(QueryDocumentSnapshot<Map<String, dynamic>> doc) parse, {
  required String source,
}) {
  final items = <T>[];
  for (final doc in docs) {
    try {
      items.add(parse(doc));
    } catch (error) {
      // Only the opaque document id is logged, never its content.
      developer.log(
        'Skipped malformed document ${doc.id}: ${error.runtimeType}',
        name: source,
      );
    }
  }
  return items;
}
