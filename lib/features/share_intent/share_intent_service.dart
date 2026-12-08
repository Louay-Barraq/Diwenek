import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

/// Content another app (TikTok, Gallery, Instagram…) shared into Diwenek.
sealed class SharedPayload {
  const SharedPayload();
}

class SharedVideo extends SharedPayload {
  final String path;
  const SharedVideo(this.path);
}

class SharedImage extends SharedPayload {
  final String path;
  const SharedImage(this.path);
}

class SharedText extends SharedPayload {
  final String text;
  const SharedText(this.text);
}

/// Holds the latest share until the UI consumes it.
class PendingShareNotifier extends Notifier<SharedPayload?> {
  StreamSubscription<List<SharedMediaFile>>? _sub;

  @override
  SharedPayload? build() {
    ref.onDispose(() => _sub?.cancel());
    if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.android)) {
      _listen();
    }
    return null;
  }

  Future<void> _listen() async {
    try {
      final initial = await ReceiveSharingIntent.instance.getInitialMedia();
      _handle(initial);
      ReceiveSharingIntent.instance.reset();
      _sub = ReceiveSharingIntent.instance.getMediaStream().listen(_handle);
    } catch (e) {
      debugPrint('Share intent unavailable: $e');
    }
  }

  void _handle(List<SharedMediaFile> files) {
    if (files.isEmpty) return;
    final f = files.first;
    final payload = switch (f.type) {
      SharedMediaType.video => SharedVideo(f.path),
      SharedMediaType.image => SharedImage(f.path),
      SharedMediaType.text || SharedMediaType.url => SharedText(f.path),
      SharedMediaType.file => (f.mimeType ?? '').startsWith('video/')
          ? SharedVideo(f.path)
          : (f.mimeType ?? '').startsWith('image/')
              ? SharedImage(f.path)
              : null,
    };
    if (payload != null) state = payload;
  }

  SharedPayload? take() {
    final p = state;
    state = null;
    return p;
  }
}

final pendingShareProvider =
    NotifierProvider<PendingShareNotifier, SharedPayload?>(PendingShareNotifier.new);
