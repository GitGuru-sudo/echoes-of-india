import 'dart:typed_data';

import 'package:echoes_of_india_client/echoes_of_india_client.dart';
import 'package:echoes_of_india/data/local_cache.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Story _story({int id = 1, String title = 'The well that the lane forgot'}) {
  final now = DateTime.utc(2026, 12, 21, 10, 30);
  return Story(
    id: id,
    placeId: 1,
    title: title,
    excerpt: 'A short summary of the well and the lane around it.',
    narrative: 'A longer account of the stepwell and the people who used it.',
    contentType: StoryContentType.communityMemory,
    sourceKind: StorySourceKind.personalMemory,
    sourceAttribution: 'Told by a neighbour',
    contributorName: 'Asha',
    permissionBasis: PermissionBasis.contributorGranted,
    permissionGranted: true,
    moderationStatus: ModerationStatus.approved,
    submittedAt: now,
    isCuratedDemo: false,
  );
}

StorySubmission _submission() => StorySubmission(
  placeTitle: 'Lodi Gardens',
  neighborhood: 'Lodi Estate',
  city: 'Delhi',
  latitude: 28.5931,
  longitude: 77.2197,
  category: PlaceCategory.heritage,
  title: 'The bench under the neem tree',
  excerpt: 'A short summary of the bench and its regulars.',
  narrative: 'A longer account written on a phone while offline in the park.',
  contentType: StoryContentType.communityMemory,
  sourceKind: StorySourceKind.personalMemory,
  sourceAttribution: 'My own memory',
  contributorName: 'Asha',
  permissionBasis: PermissionBasis.contributorGranted,
  permissionStatementVersion: 'v1',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('public story catalog survives a save/load round-trip', () async {
    final prefs = await SharedPreferences.getInstance();
    final cache = LocalCache(prefs);
    final story = _story();
    await cache.savePublicStories(
      [story],
      {'photo-1': 'https://example.test/p.jpg'},
    );

    final loaded = await cache.loadPublicStories();
    expect(loaded, isNotNull);
    expect(loaded!.stories, hasLength(1));
    expect(loaded.stories.single.title, story.title);
    expect(loaded.stories.single.moderationStatus, ModerationStatus.approved);
    expect(
      loaded.stories.single.permissionBasis,
      PermissionBasis.contributorGranted,
    );
    expect(loaded.photoUrls['photo-1'], 'https://example.test/p.jpg');
    expect(loaded.fetchedAt.isUtc, isFalse);

    await cache.clearPublicStories();
    expect(await cache.loadPublicStories(), isNull);
  });

  test(
    'a corrupt cached story is skipped instead of losing the cache',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final cache = LocalCache(prefs);
      await cache.savePublicStories([_story(id: 7)], const {});
      // Corrupt one entry inside the stored list.
      final raw = prefs.getString('echoes.cache.public_stories.v1')!;
      await prefs.setString(
        'echoes.cache.public_stories.v1',
        '[{"broken":true},${raw.substring(1)}',
      );
      final loaded = await cache.loadPublicStories();
      expect(loaded, isNotNull);
      expect(loaded!.stories, hasLength(1));
      expect(loaded.stories.single.id, 7);
    },
  );

  test('outbox keeps a submission and its photo until delivered', () async {
    final prefs = await SharedPreferences.getInstance();
    final cache = LocalCache(prefs);
    final item = OutboxItem(
      id: 'abc',
      submission: _submission(),
      ownerUserId: 'user-a',
      photoBytes: Uint8List.fromList([1, 2, 3, 4]),
      photoMimeType: 'image/jpeg',
      savedAt: DateTime.utc(2026, 12, 21, 11),
    );
    await cache.saveOutbox([item]);

    final loaded = await cache.loadOutbox();
    expect(loaded, hasLength(1));
    final restored = loaded.single;
    expect(restored.id, 'abc');
    expect(restored.ownerUserId, 'user-a');
    expect(restored.belongsTo('user-a'), isTrue);
    expect(restored.belongsTo('user-b'), isFalse);
    expect(restored.belongsTo(null), isFalse);
    expect(restored.submission.title, 'The bench under the neem tree');
    expect(
      restored.submission.permissionBasis,
      PermissionBasis.contributorGranted,
    );
    expect(restored.photoBytes, [1, 2, 3, 4]);
    expect(restored.photoMimeType, 'image/jpeg');
    expect(restored.isBlocked, isFalse);

    final blocked = restored.copyWith(
      lastError: 'The server refused this story.',
    );
    expect(blocked.isBlocked, isTrue);
    expect(blocked.lastError, 'The server refused this story.');
    expect(blocked.ownerUserId, 'user-a');

    await cache.saveOutbox([]);
    expect(await cache.loadOutbox(), isEmpty);
  });

  test(
    'contributor name is remembered, trimmed and never stores blanks',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final cache = LocalCache(prefs);
      expect(cache.contributorName, isNull);
      await cache.saveContributorName('  Asha  ');
      expect(cache.contributorName, 'Asha');
      await cache.saveContributorName('   ');
      expect(cache.contributorName, 'Asha');
    },
  );
}
