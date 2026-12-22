import 'dart:math';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../common/rate_limiter.dart';
import '../generated/protocol.dart';
import 'geo.dart';

/// Signed-in contributions: submitting a story and listing your own stories.
class ContributionEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static const int maxPhotoBytes = 5 * 1024 * 1024;

  /// Each contributor may file this many stories per window. The limit keeps
  /// a single account from flooding the review queue and its photo storage.
  static final RateLimiter _submitLimiter = RateLimiter(
    maxRequests: 8,
    window: const Duration(minutes: 10),
  );
  static const int _matchRadiusMeters = 100;
  static const Map<String, String> _photoExtensions = {
    'image/jpeg': 'jpg',
    'image/png': 'png',
    'image/webp': 'webp',
  };

  /// Files a new story for moderation. The story always starts as `pending`,
  /// even when the contributor reports permission to publish. An existing
  /// place within about 100 meters with the same name is reused.
  Future<Story> submitStory(
    Session session,
    StorySubmission submission, {
    ByteData? photoBytes,
    String? photoMimeType,
  }) async {
    final user = session.authenticated;
    if (user == null) {
      throw StoryValidationException(
        message: 'Sign in before sharing a story.',
      );
    }

    final wait = _submitLimiter.retryAfter(user.userIdentifier);
    if (wait != null) {
      throw StoryValidationException(
        message:
            'You have shared several stories in a short time. '
            'Please try again in ${describeWait(wait)}.',
      );
    }

    final placeTitle = _required(submission.placeTitle, 'Place name', 2, 120);
    final city = _required(submission.city, 'City', 2, 80);
    final neighborhood = _optional(
      submission.neighborhood,
      'Neighbourhood',
      100,
    );
    final placeDescription = _optional(
      submission.placeDescription,
      'Place description',
      500,
    );
    final title = _required(submission.title, 'Story title', 3, 140);
    final excerpt = _required(submission.excerpt, 'Short summary', 10, 500);
    final narrative = _required(submission.narrative, 'Full story', 20, 10000);
    final eraLabel = _optional(submission.eraLabel, 'Era or period', 80);
    final contributorName = _required(
      submission.contributorName,
      'Your name',
      2,
      100,
    );
    final sourceTitle = _optional(
      submission.sourceTitle,
      'Source name',
      200,
    );
    final sourceAttribution = _required(
      submission.sourceAttribution,
      'Attribution',
      2,
      200,
    );
    final sourceNote = _optional(submission.sourceNote, 'Source note', 1000);

    if (submission.latitude.isNaN ||
        submission.latitude < -90 ||
        submission.latitude > 90) {
      throw StoryValidationException(
        message: 'Latitude must be between -90 and 90.',
      );
    }
    if (submission.longitude.isNaN ||
        submission.longitude < -180 ||
        submission.longitude > 180) {
      throw StoryValidationException(
        message: 'Longitude must be between -180 and 180.',
      );
    }

    if (submission.sourceKind == StorySourceKind.illustrativeDemo) {
      throw StoryValidationException(
        message:
            'Choose a real source type. Invented sample text is only used by '
            'the curated demo data.',
      );
    }
    if ((submission.sourceKind == StorySourceKind.publication ||
            submission.sourceKind == StorySourceKind.historicalRecord) &&
        sourceTitle == null) {
      throw StoryValidationException(
        message: 'Name the publication or record this story comes from.',
      );
    }

    final sourceUrl = _optionalUrl(submission.sourceUrl);
    final permissionGranted =
        submission.permissionBasis != PermissionBasis.unclear;
    final now = DateTime.now().toUtc();

    String? photoKey;
    String? storedMimeType;
    if (photoBytes != null) {
      _submitLimiter.tryAcquire(user.userIdentifier);
      storedMimeType = photoMimeType?.trim().toLowerCase();
      final extension = _photoExtensions[storedMimeType];
      if (extension == null) {
        throw StoryValidationException(
          message: 'Photos must be JPEG, PNG or WebP.',
        );
      }
      if (photoBytes.lengthInBytes == 0 ||
          photoBytes.lengthInBytes > maxPhotoBytes) {
        throw StoryValidationException(
          message: 'Photos must be no larger than 5 MB.',
        );
      }
      photoKey =
          'story-photos/${now.millisecondsSinceEpoch}-${_randomToken()}.$extension';
      await session.storage.storeFile(
        storageId: 'public',
        path: photoKey,
        byteData: photoBytes,
      );
    }

    try {
      final place = await _findOrCreatePlace(
        session,
        title: placeTitle,
        neighborhood: neighborhood,
        city: city,
        description: placeDescription,
        latitude: submission.latitude,
        longitude: submission.longitude,
        category: submission.category,
        now: now,
      );

      final story = await Story.db.insertRow(
        session,
        Story(
          placeId: place.id!,
          title: title,
          excerpt: excerpt,
          narrative: narrative,
          eraLabel: eraLabel,
          photoStorageKey: photoKey,
          photoMimeType: storedMimeType,
          contentType: submission.contentType,
          sourceKind: submission.sourceKind,
          sourceTitle: sourceTitle,
          sourceUrl: sourceUrl,
          sourceAttribution: sourceAttribution,
          sourceNote: sourceNote,
          contributorName: contributorName,
          permissionBasis: submission.permissionBasis,
          permissionGranted: permissionGranted,
          permissionGrantedAt: permissionGranted ? now : null,
          permissionStatementVersion: permissionGranted
              ? (submission.permissionStatementVersion ?? 'v1')
              : null,
          moderationStatus: ModerationStatus.pending,
          submittedAt: now,
          submitterUserId: user.userIdentifier,
          isCuratedDemo: false,
        ),
      );

      return (await Story.db.findById(
            session,
            story.id!,
            include: Story.include(place: Place.include()),
          )) ??
          story;
    } catch (_) {
      if (photoKey != null) {
        await session.storage.deleteFile(storageId: 'public', path: photoKey);
      }
      rethrow;
    }
  }

  /// Stories submitted by the signed-in user, newest first, with their
  /// moderation status.
  Future<List<Story>> mySubmissions(Session session) async {
    final user = session.authenticated;
    if (user == null) return const [];

    return Story.db.find(
      session,
      where: (t) => t.submitterUserId.equals(user.userIdentifier),
      include: Story.include(place: Place.include()),
      orderByList: (t) => [t.submittedAt.desc(), t.id.desc()],
    );
  }

  Future<Place> _findOrCreatePlace(
    Session session, {
    required String title,
    required String? neighborhood,
    required String city,
    required String? description,
    required double latitude,
    required double longitude,
    required PlaceCategory category,
    required DateTime now,
  }) async {
    const latitudeDelta = _matchRadiusMeters / 111320;
    final cosLatitude = cos(latitude * pi / 180).abs().clamp(0.01, 1.0);
    final longitudeDelta = _matchRadiusMeters / (111320 * cosLatitude);

    final candidates = await Place.db.find(
      session,
      where: (t) =>
          t.latitude.between(
            latitude - latitudeDelta,
            latitude + latitudeDelta,
          ) &
          t.longitude.between(
            longitude - longitudeDelta,
            longitude + longitudeDelta,
          ),
    );

    final normalizedTitle = _normalize(title);
    for (final candidate in candidates) {
      if (_normalize(candidate.title) != normalizedTitle) continue;
      final distance = distanceMeters(
        latitude,
        longitude,
        candidate.latitude,
        candidate.longitude,
      );
      if (distance <= _matchRadiusMeters) return candidate;
    }

    return Place.db.insertRow(
      session,
      Place(
        title: title,
        neighborhood: neighborhood,
        city: city,
        description:
            description ??
            '$title in ${neighborhood ?? city}, $city. '
                'A place shared by the community.',
        latitude: latitude,
        longitude: longitude,
        category: category,
        isCuratedDemo: false,
        createdAt: now,
      ),
    );
  }

  String _required(String value, String label, int min, int max) {
    final trimmed = value.trim();
    if (trimmed.length < min || trimmed.length > max) {
      throw StoryValidationException(
        message:
            '$label must be between $min and $max characters '
            '(it is ${trimmed.length}).',
      );
    }
    return trimmed;
  }

  String? _optional(String? value, String label, int max) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    if (trimmed.length > max) {
      throw StoryValidationException(
        message: '$label must be $max characters or fewer.',
      );
    }
    return trimmed;
  }

  String? _optionalUrl(String? value) {
    final trimmed = _optional(value, 'Source link', 500);
    if (trimmed == null) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        !(uri.scheme == 'http' || uri.scheme == 'https') ||
        uri.host.isEmpty) {
      throw StoryValidationException(
        message: 'Source link must be a full http or https address.',
      );
    }
    return uri.toString();
  }

  String _normalize(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  String _randomToken() {
    final random = Random.secure();
    return List.generate(
      8,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }
}
