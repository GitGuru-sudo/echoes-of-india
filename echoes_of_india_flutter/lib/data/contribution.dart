import 'dart:typed_data';

import 'package:echoes_of_india_client/echoes_of_india_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../client.dart';
import '../core/labels.dart';
import 'local_cache.dart';
import 'providers.dart';

/// The signed-in contributor's own stories, newest first, in every
/// moderation state. Empty when signed out.
final mySubmissionsProvider = FutureProvider.autoDispose<List<Story>>((
  ref,
) async {
  final signedIn = ref.watch(authProvider).isSignedIn;
  if (!signedIn) return const <Story>[];
  final repo = ref.watch(storyRepositoryProvider);
  final stories = await repo.fetchMySubmissions();
  await repo.resolvePhotoUrls([
    for (final story in stories)
      if (story.photoStorageKey case final key?) key,
  ]);
  return stories;
});

/// Result of trying to deliver locally queued submissions.
class OutboxFlushResult {
  const OutboxFlushResult({
    this.sent = 0,
    this.rejected = 0,
    this.remaining = 0,
    this.error,
  });

  final int sent;
  final int rejected;
  final int remaining;
  final String? error;

  bool get didNothing => sent == 0 && rejected == 0 && error == null;
}

/// Submissions written on this device that have not reached the server yet.
/// When a submission fails because the visitor is offline, the full story
/// (including the compressed photo) is kept here and delivered later.
final outboxProvider = AsyncNotifierProvider<OutboxNotifier, List<OutboxItem>>(
  OutboxNotifier.new,
);

class OutboxNotifier extends AsyncNotifier<List<OutboxItem>> {
  bool _flushing = false;

  @override
  Future<List<OutboxItem>> build() => ref.read(localCacheProvider).loadOutbox();

  /// The id of the account currently signed in on this device, or null.
  String? _currentUserId() =>
      ref.read(clientProvider).auth.authInfo?.authUserId.toString();

  Future<List<OutboxItem>> _current(LocalCache cache) async =>
      state.valueOrNull ?? await cache.loadOutbox();

  Future<void> _persist(LocalCache cache, List<OutboxItem> items) async {
    await cache.saveOutbox(items);
    state = AsyncData(items);
  }

  Future<void> enqueue(
    StorySubmission submission, {
    Uint8List? photoBytes,
    String? photoMimeType,
  }) async {
    final cache = ref.read(localCacheProvider);
    final items = await _current(cache);
    final item = OutboxItem(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      submission: submission,
      ownerUserId: _currentUserId() ?? '',
      photoBytes: photoBytes,
      photoMimeType: photoMimeType,
      savedAt: DateTime.now(),
    );
    await _persist(cache, [...items, item]);
  }

  Future<void> remove(String id) async {
    final cache = ref.read(localCacheProvider);
    final items = await _current(cache);
    await _persist(cache, [
      for (final item in items)
        if (item.id != id) item,
    ]);
  }

  /// Clears the recorded validation error so the item will be tried again.
  Future<void> retryItem(String id) async {
    final cache = ref.read(localCacheProvider);
    final items = await _current(cache);
    await _persist(cache, [
      for (final item in items)
        if (item.id == id)
          OutboxItem(
            id: item.id,
            submission: item.submission,
            ownerUserId: item.ownerUserId,
            photoBytes: item.photoBytes,
            photoMimeType: item.photoMimeType,
            savedAt: item.savedAt,
          )
        else
          item,
    ]);
  }

  /// Tries to deliver this account's queued stories that are not blocked by a
  /// validation error. Stories queued by a different account on the same
  /// device are left untouched. Stops at the first network failure, leaving
  /// the rest queued.
  Future<OutboxFlushResult> flush() async {
    if (_flushing) return const OutboxFlushResult();
    final cache = ref.read(localCacheProvider);
    var items = await _current(cache);
    if (items.isEmpty) return const OutboxFlushResult();

    final userId = _currentUserId();
    if (userId == null) {
      return const OutboxFlushResult(
        error: 'Sign in to send the stories saved on this device.',
      );
    }
    final mine = items.where((item) => item.belongsTo(userId)).toList();
    if (mine.isEmpty) return const OutboxFlushResult();

    _flushing = true;
    final repo = ref.read(storyRepositoryProvider);
    var sent = 0;
    var rejected = 0;
    String? error;
    try {
      for (final item in [...mine]) {
        if (item.isBlocked) continue;
        try {
          await repo.submitStory(
            item.submission,
            photoBytes: item.photoBytes,
            photoMimeType: item.photoMimeType,
          );
          sent++;
          items = [
            for (final entry in items)
              if (entry.id != item.id) entry,
          ];
          await _persist(cache, items);
        } on StoryValidationException catch (validation) {
          rejected++;
          items = [
            for (final entry in items)
              if (entry.id == item.id)
                entry.copyWith(lastError: validation.message)
              else
                entry,
          ];
          await _persist(cache, items);
        } catch (failure) {
          error = friendlyError(failure);
          break;
        }
      }
    } finally {
      _flushing = false;
    }

    if (sent > 0) ref.invalidate(mySubmissionsProvider);
    return OutboxFlushResult(
      sent: sent,
      rejected: rejected,
      remaining: items.where((item) => item.belongsTo(userId)).length,
      error: error,
    );
  }
}
