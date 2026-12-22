import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../common/rate_limiter.dart';
import '../generated/protocol.dart';

/// The editorial desk. Every method requires a signed-in user and the review
/// passcode configured as `moderatorPasscode` in `config/passwords.yaml`.
///
/// Approval is a publishing decision: it only means the story may appear on
/// the public map. It is not a finding that the account is historically
/// accurate. Stories without an established permission basis can never be
/// approved.
class ModerationEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static const _passcodeKey = 'moderatorPasscode';

  /// Incorrect passcodes allowed per signed-in user inside [_lockoutWindow].
  /// The passcode itself is never stored or logged.
  static final RateLimiter _failedPasscodes = RateLimiter(
    maxRequests: 5,
    window: const Duration(minutes: 10),
  );

  /// Overall review-desk calls allowed per signed-in user per minute.
  static final RateLimiter _deskCalls = RateLimiter(
    maxRequests: 120,
    window: const Duration(minutes: 1),
  );

  /// Stories waiting for an editorial decision, oldest first so the queue is
  /// worked in order.
  Future<List<Story>> listQueue(
    Session session,
    String passcode, {
    ModerationStatus? status,
  }) async {
    _checkPasscode(session, passcode);
    final wanted = status ?? ModerationStatus.pending;

    return Story.db.find(
      session,
      where: (t) => t.moderationStatus.equals(wanted),
      include: Story.include(place: Place.include()),
      orderByList: (t) => [t.submittedAt.asc(), t.id.asc()],
    );
  }

  /// Approves a pending or rejected story for publication.
  Future<Story> approveStory(
    Session session,
    String passcode,
    int storyId, {
    String? note,
  }) async {
    _checkPasscode(session, passcode);
    final story = await _loadStory(session, storyId);

    if (!story.permissionGranted) {
      throw StoryValidationException(
        message:
            'Cannot approve: permission to publish is not established. '
            'The story stays off the public map until it is.',
      );
    }
    if (story.sourceKind == StorySourceKind.illustrativeDemo &&
        !story.isCuratedDemo) {
      throw StoryValidationException(
        message:
            'Invented sample text may only be published as curated demo data.',
      );
    }

    return _decide(
      session,
      story,
      status: ModerationStatus.approved,
      note: _cleanNote(
        note,
        fallback:
            'Approved for publication. Approval is a publishing decision, '
            'not a finding that the account is historically accurate.',
      ),
    );
  }

  /// Holds a story back from the public map.
  Future<Story> rejectStory(
    Session session,
    String passcode,
    int storyId, {
    String? note,
  }) async {
    _checkPasscode(session, passcode);
    final story = await _loadStory(session, storyId);

    return _decide(
      session,
      story,
      status: ModerationStatus.rejected,
      note: _cleanNote(
        note,
        fallback:
            'Held back from the public map. The story stays here with the '
            'review desk.',
      ),
    );
  }

  Future<Story> _decide(
    Session session,
    Story story, {
    required ModerationStatus status,
    required String note,
  }) async {
    final updated = await Story.db.updateRow(
      session,
      story.copyWith(
        moderationStatus: status,
        reviewedAt: DateTime.now().toUtc(),
        reviewerNotes: note,
      ),
      columns: (t) => [t.moderationStatus, t.reviewedAt, t.reviewerNotes],
    );

    return (await Story.db.findById(
          session,
          updated.id!,
          include: Story.include(place: Place.include()),
        )) ??
        updated;
  }

  Future<Story> _loadStory(Session session, int storyId) async {
    final story = await Story.db.findById(
      session,
      storyId,
      include: Story.include(place: Place.include()),
    );
    if (story == null) {
      throw StoryValidationException(message: 'Story $storyId was not found.');
    }
    return story;
  }

  String _cleanNote(String? note, {required String fallback}) {
    final trimmed = note?.trim() ?? '';
    if (trimmed.isEmpty) return fallback;
    if (trimmed.length > 1000) {
      throw StoryValidationException(
        message: 'Reviewer notes must be 1000 characters or fewer.',
      );
    }
    return trimmed;
  }

  void _checkPasscode(Session session, String passcode) {
    final userId = session.authenticated?.userIdentifier ?? 'anonymous';
    final callWait = _deskCalls.retryAfter(userId);
    if (callWait != null) {
      throw StoryValidationException(
        message:
            'The review desk is busy. Please try again in '
            '${describeWait(callWait)}.',
      );
    }
    final lockout = _failedPasscodes.retryAfter(userId);
    if (lockout != null) {
      throw StoryValidationException(
        message:
            'Too many incorrect passcode attempts. Try again in '
            '${describeWait(lockout)}.',
      );
    }
    _deskCalls.tryAcquire(userId);

    final expected = session.serverpod.getPassword(_passcodeKey);
    if (expected == null || expected.isEmpty) {
      throw StoryValidationException(
        message:
            'The review desk is not configured on this server. Set '
            '`moderatorPasscode` in config/passwords.yaml.',
      );
    }

    final given = utf8.encode(passcode.trim());
    final wanted = utf8.encode(expected);
    var difference = given.length ^ wanted.length;
    for (var i = 0; i < given.length && i < wanted.length; i++) {
      difference |= given[i] ^ wanted[i];
    }
    if (difference != 0) {
      final allowed = _failedPasscodes.tryAcquire(userId);
      throw StoryValidationException(
        message: allowed
            ? 'That review passcode is not correct.'
            : 'That review passcode is not correct. Too many failed attempts; '
                  'this account is paused for ${describeWait(_lockoutWindow)}.',
      );
    }
    _failedPasscodes.reset(userId);
  }

  static const _lockoutWindow = Duration(minutes: 10);
}
