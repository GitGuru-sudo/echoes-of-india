import 'package:echoes_of_india_client/echoes_of_india_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'contribution.dart';
import 'providers.dart';

/// The review-desk passcode entered by the moderator. It lives only in
/// memory: never written to disk, never logged, never bundled in the app.
/// The server holds the real value in `config/passwords.yaml` and checks it
/// on every moderation call, alongside the signed-in user requirement.
final moderationPasscodeProvider = StateProvider<String?>((ref) => null);

/// Which moderation list is showing.
final moderationTabProvider = StateProvider<ModerationStatus>(
  (ref) => ModerationStatus.pending,
);

/// Stories in one moderation state. Only fetched once the desk is unlocked.
final moderationQueueProvider = FutureProvider.autoDispose
    .family<List<Story>, ModerationStatus>((
      ref,
      status,
    ) async {
      final passcode = ref.watch(moderationPasscodeProvider);
      if (passcode == null || passcode.isEmpty) {
        throw StateError('The review desk is locked.');
      }
      final repo = ref.watch(storyRepositoryProvider);
      final stories = await repo.fetchModerationQueue(passcode, status: status);
      await repo.resolvePhotoUrls([
        for (final story in stories)
          if (story.photoStorageKey case final key?) key,
      ]);
      return stories;
    });

/// Actions available at the review desk. Every call goes to the server, which
/// re-checks the signed-in user and the passcode and enforces that a story
/// without an established permission basis can never be approved.
class ModerationDesk {
  ModerationDesk(this._ref);

  final Ref _ref;

  String get _passcode {
    final passcode = _ref.read(moderationPasscodeProvider);
    if (passcode == null || passcode.isEmpty) {
      throw StateError('The review desk is locked.');
    }
    return passcode;
  }

  /// Checks the passcode against the server by loading the pending queue.
  /// Throws [StoryValidationException] (or another error) when refused.
  Future<void> unlock(String passcode) async {
    final trimmed = passcode.trim();
    if (trimmed.isEmpty) {
      throw StoryValidationException(
        message: 'Enter the review-desk passcode.',
      );
    }
    await _ref
        .read(storyRepositoryProvider)
        .fetchModerationQueue(trimmed, status: ModerationStatus.pending);
    _ref.read(moderationPasscodeProvider.notifier).state = trimmed;
  }

  void lock() {
    _ref.read(moderationPasscodeProvider.notifier).state = null;
  }

  Future<Story> approve(int storyId, {String? note}) async {
    final updated = await _ref
        .read(storyRepositoryProvider)
        .approveStory(_passcode, storyId, note: note);
    _afterDecision();
    return updated;
  }

  Future<Story> reject(int storyId, {String? note}) async {
    final updated = await _ref
        .read(storyRepositoryProvider)
        .rejectStory(_passcode, storyId, note: note);
    _afterDecision();
    return updated;
  }

  /// Makes the new state visible everywhere at once: the moderation lists,
  /// the contributor's own list and the public map/catalog, which is where a
  /// freshly approved story must appear without any restart.
  void _afterDecision() {
    _ref.invalidate(moderationQueueProvider);
    _ref.invalidate(publicStoriesProvider);
    _ref.invalidate(mySubmissionsProvider);
  }
}

final moderationDeskProvider = Provider<ModerationDesk>(
  (ref) => ModerationDesk(ref),
);
