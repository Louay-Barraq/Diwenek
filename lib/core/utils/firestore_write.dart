import 'dart:async';

/// Firestore write futures only complete once the server acknowledges the
/// write, which never happens while offline (the write is still applied to
/// the local cache and synced later). We wait briefly so real errors such as
/// `permission-denied` still surface, then treat the write as queued.
Future<void> commitWrite(Future<void> write) async {
  try {
    await write.timeout(const Duration(seconds: 4));
  } on TimeoutException {
    // Offline or slow network: the write is queued and will sync later.
  }
}
