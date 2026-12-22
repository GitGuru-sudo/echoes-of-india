import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'geo.dart';

/// Public read access to approved stories and their places.
class StoryEndpoint extends Endpoint {
  /// Approved stories with permission to publish, newest first.
  ///
  /// The optional filters narrow the result by free text, kind of place and
  /// kind of story. Filtering happens after the public-visibility rules so a
  /// pending or unpermitted story can never leak through a search.
  Future<List<Story>> listPublicStories(
    Session session, {
    String? query,
    PlaceCategory? category,
    StoryContentType? contentType,
  }) async {
    final rows = await _publicStories(session);
    final needle = query?.trim().toLowerCase() ?? '';

    return rows.where((story) {
      final place = story.place;
      if (category != null && place?.category != category) return false;
      if (contentType != null && story.contentType != contentType) return false;
      if (needle.isEmpty) return true;
      final haystack =
          '${story.title} ${story.excerpt} ${story.narrative} '
                  '${place?.title ?? ''} ${place?.neighborhood ?? ''} '
                  '${place?.city ?? ''}'
              .toLowerCase();
      return haystack.contains(needle);
    }).toList();
  }

  /// A single story with its place. Only public stories, or a story submitted
  /// by the signed-in user, can be read.
  Future<Story?> getStory(Session session, int id) async {
    final story = await Story.db.findById(
      session,
      id,
      include: Story.include(place: Place.include()),
    );
    if (story == null) return null;

    final userId = session.authenticated?.userIdentifier;
    final isPublic = _isPublic(story);
    final isOwn = userId != null && story.submitterUserId == userId;
    if (!isPublic && !isOwn) return null;

    return story;
  }

  /// Public stories whose place is within [radiusMeters] of the given point,
  /// closest first.
  Future<List<Story>> nearbyStories(
    Session session,
    double latitude,
    double longitude, {
    double radiusMeters = 1500,
    int limit = 50,
  }) async {
    final radius = radiusMeters.clamp(25.0, 50000.0);
    final maxResults = limit.clamp(1, 100);
    final rows = await _publicStories(session);

    final matches = <({Story story, double distance})>[];
    for (final story in rows) {
      final place = story.place;
      if (place == null) continue;
      final distance = distanceMeters(
        latitude,
        longitude,
        place.latitude,
        place.longitude,
      );
      if (distance <= radius) {
        matches.add((story: story, distance: distance));
      }
    }
    matches.sort((a, b) => a.distance.compareTo(b.distance));
    return [for (final match in matches.take(maxResults)) match.story];
  }

  /// Resolves stored photo keys to public download URLs. Keys without a
  /// stored file are left out of the map.
  Future<Map<String, String>> photoUrls(
    Session session,
    List<String> storageKeys,
  ) async {
    final keys = storageKeys.where((key) => key.isNotEmpty).toSet().toList();
    if (keys.isEmpty) return const {};

    final urls = await session.storage.publicDownloadUrls(
      storageId: 'public',
      paths: keys,
    );
    return {
      for (final (index, url) in urls.indexed)
        if (url != null) keys[index]: url.toString(),
    };
  }

  Future<List<Story>> _publicStories(Session session) {
    return Story.db.find(
      session,
      where: (t) =>
          t.moderationStatus.equals(ModerationStatus.approved) &
          t.permissionGranted.equals(true),
      include: Story.include(place: Place.include()),
      orderByList: (t) => [t.submittedAt.desc(), t.id.desc()],
    );
  }

  bool _isPublic(Story story) =>
      story.moderationStatus == ModerationStatus.approved &&
      story.permissionGranted;
}
