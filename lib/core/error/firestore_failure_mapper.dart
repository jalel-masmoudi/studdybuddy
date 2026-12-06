import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'failure.dart';

const Duration _offlineQueueGrace = Duration(seconds: 4);

/// Awaits a Firestore write briefly so online errors throw immediately while
/// offline writes queued in local cache do not hang the UI.
Future<void> awaitQueuedWrite(Future<void> writeFuture) async {
  try {
    await writeFuture.timeout(_offlineQueueGrace);
  } on TimeoutException {
    // Firestore persists pending writes in local cache while offline.
  }
}

/// Maps a [FirebaseException] from Cloud Firestore to a user-safe [Failure].
Failure mapFirestoreFailure(
  FirebaseException exception, {
  String notFoundMessage = 'Requested item was not found.',
  String fallbackMessage = 'Could not sync your data. Try again.',
}) {
  switch (exception.code) {
    case 'unavailable':
    case 'deadline-exceeded':
      return const NetworkFailure('No connection. Try again.');
    case 'not-found':
      return NotFoundFailure(notFoundMessage);
    case 'permission-denied':
    case 'unauthenticated':
      return const AuthFailure('Please sign in to continue.');
    default:
      return NetworkFailure(fallbackMessage);
  }
}
