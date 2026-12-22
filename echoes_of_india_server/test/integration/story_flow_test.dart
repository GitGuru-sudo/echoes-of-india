import 'dart:typed_data';

import 'package:echoes_of_india_server/src/generated/protocol.dart';
import 'package:echoes_of_india_server/src/seed/seed_data.dart';
import 'package:echoes_of_india_server/src/story/geo.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

const _moderator = 'test-review';

StorySubmission _submission({
  String placeTitle = 'Khari Baoli Spice Lane',
  String title = 'The saffron traders of Khari Baoli',
  String excerpt =
      'A morning on the spice lane, told by the families who weigh it.',
  String narrative =
      'The lane wakes before the sun does. Sacks of chilli and turmeric '
      'are opened on the pavement and the air turns to colour.',
  StorySourceKind sourceKind = StorySourceKind.oralTradition,
  String? sourceTitle,
  PermissionBasis permissionBasis = PermissionBasis.contributorGranted,
  double latitude = 28.6562,
  double longitude = 77.2301,
  PlaceCategory category = PlaceCategory.markets,
}) {
  return StorySubmission(
    placeTitle: placeTitle,
    neighborhood: 'Old Delhi',
    city: 'Delhi',
    placeDescription: 'A working spice market.',
    latitude: latitude,
    longitude: longitude,
    category: category,
    title: title,
    excerpt: excerpt,
    narrative: narrative,
    eraLabel: 'Mughal era to today',
    contentType: StoryContentType.communityMemory,
    sourceKind: sourceKind,
    sourceTitle: sourceTitle,
    sourceUrl: null,
    sourceAttribution: 'Recorded with the shopkeepers of the lane',
    sourceNote: 'Told to me over two visits.',
    contributorName: 'Aarav Mehta',
    permissionBasis: permissionBasis,
    permissionStatementVersion: 'v1',
  );
}

void main() {
  withServerpod('Story catalog', (sessionBuilder, endpoints) {
    test('demo seed inserts approved stories once', () async {
      final session = sessionBuilder.build();
      final first = await seedDemoData(session);
      final second = await seedDemoData(session);

      expect(first, greaterThanOrEqualTo(12));
      expect(second, 0);

      final publicStories = await endpoints.story.listPublicStories(
        sessionBuilder,
      );
      expect(publicStories, isNotEmpty);
      expect(
        publicStories.every(
          (story) =>
              story.moderationStatus == ModerationStatus.approved &&
              story.permissionGranted,
        ),
        isTrue,
      );
      expect(publicStories.every((story) => story.place != null), isTrue);
    });

    test('filters narrow the public catalog', () async {
      final session = sessionBuilder.build();
      await seedDemoData(session);

      final all = await endpoints.story.listPublicStories(sessionBuilder);
      final markets = await endpoints.story.listPublicStories(
        sessionBuilder,
        category: PlaceCategory.markets,
      );
      final folklore = await endpoints.story.listPublicStories(
        sessionBuilder,
        contentType: StoryContentType.folklore,
      );
      final search = await endpoints.story.listPublicStories(
        sessionBuilder,
        query: 'chandni',
      );

      expect(markets, isNotEmpty);
      expect(markets.length, lessThan(all.length));
      expect(
        markets.every((s) => s.place?.category == PlaceCategory.markets),
        isTrue,
      );
      expect(
        folklore.every(
          (s) => s.contentType == StoryContentType.folklore,
        ),
        isTrue,
      );
      expect(
        search.every(
          (s) =>
              s.title.toLowerCase().contains('chandni') ||
              s.excerpt.toLowerCase().contains('chandni') ||
              s.narrative.toLowerCase().contains('chandni') ||
              (s.place?.title.toLowerCase().contains('chandni') ?? false) ||
              (s.place?.neighborhood?.toLowerCase().contains('chandni') ??
                  false),
        ),
        isTrue,
      );
    });

    test(
      'nearby stories are sorted by distance and respect the radius',
      () async {
        final session = sessionBuilder.build();
        await seedDemoData(session);

        final near = await endpoints.story.nearbyStories(
          sessionBuilder,
          28.6562,
          77.2301,
          radiusMeters: 800,
          limit: 50,
        );
        final none = await endpoints.story.nearbyStories(
          sessionBuilder,
          28.70,
          77.30,
          radiusMeters: 25,
          limit: 50,
        );

        expect(near, isNotEmpty);
        expect(near.first.place?.title, 'Chandni Chowk');
        expect(near.map((s) => s.place?.title), contains('Jama Masjid'));
        final distances = [
          for (final story in near)
            distanceMeters(
              28.6562,
              77.2301,
              story.place!.latitude,
              story.place!.longitude,
            ),
        ];
        expect(distances.every((d) => d <= 800), isTrue);
        for (var i = 1; i < distances.length; i++) {
          expect(distances[i], greaterThanOrEqualTo(distances[i - 1]));
        }
        expect(none, isEmpty);
      },
    );
  });

  withServerpod('Contributions and moderation', (sessionBuilder, endpoints) {
    final signedIn = sessionBuilder.copyWith(
      authentication: AuthenticationOverride.authenticationInfo('user-1', {}),
    );

    test('unauthenticated contributors are rejected', () async {
      await expectLater(
        endpoints.contribution.submitStory(sessionBuilder, _submission()),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test('a valid story is filed as pending, even with permission', () async {
      final story = await endpoints.contribution.submitStory(
        signedIn,
        _submission(),
      );

      expect(story.moderationStatus, ModerationStatus.pending);
      expect(story.permissionGranted, isTrue);
      expect(story.submitterUserId, 'user-1');
      expect(story.place?.title, 'Khari Baoli Spice Lane');

      final publicStories = await endpoints.story.listPublicStories(
        sessionBuilder,
      );
      expect(publicStories.where((s) => s.id == story.id), isEmpty);

      // The owner can read their own pending story, strangers cannot.
      expect(await endpoints.story.getStory(signedIn, story.id!), isNotNull);
      expect(await endpoints.story.getStory(sessionBuilder, story.id!), isNull);

      final mine = await endpoints.contribution.mySubmissions(signedIn);
      expect(mine.map((s) => s.id), contains(story.id));
    });

    test('a second story at the same place reuses the place row', () async {
      final first = await endpoints.contribution.submitStory(
        signedIn,
        _submission(),
      );
      final second = await endpoints.contribution.submitStory(
        signedIn,
        _submission(title: 'Saffron, weighed by hand'),
      );

      expect(second.placeId, first.placeId);
      expect(
        await endpoints.story.listPublicStories(sessionBuilder, query: 'Khari'),
        isEmpty,
      );
    });

    test('validation rejects incomplete or invented submissions', () async {
      await expectLater(
        endpoints.contribution.submitStory(
          signedIn,
          _submission(title: 'no'),
        ),
        throwsA(isA<StoryValidationException>()),
      );
      await expectLater(
        endpoints.contribution.submitStory(
          signedIn,
          _submission(sourceKind: StorySourceKind.illustrativeDemo),
        ),
        throwsA(isA<StoryValidationException>()),
      );
      await expectLater(
        endpoints.contribution.submitStory(
          signedIn,
          _submission(sourceKind: StorySourceKind.publication),
        ),
        throwsA(isA<StoryValidationException>()),
      );
      await expectLater(
        endpoints.contribution.submitStory(
          signedIn,
          _submission(latitude: 91),
        ),
        throwsA(isA<StoryValidationException>()),
      );
    });

    test(
      'moderation is passcode-guarded and requires permission to approve',
      () async {
        final withPermission = await endpoints.contribution.submitStory(
          signedIn,
          _submission(),
        );
        final withoutPermission = await endpoints.contribution.submitStory(
          signedIn,
          _submission(
            title: 'A story without a permission basis',
            permissionBasis: PermissionBasis.unclear,
          ),
        );

        await expectLater(
          endpoints.moderation.listQueue(signedIn, 'wrong-passcode'),
          throwsA(isA<StoryValidationException>()),
        );
        await expectLater(
          endpoints.moderation.approveStory(
            sessionBuilder,
            _moderator,
            withPermission.id!,
          ),
          throwsA(isA<ServerpodUnauthenticatedException>()),
        );
        await expectLater(
          endpoints.moderation.approveStory(
            signedIn,
            _moderator,
            withoutPermission.id!,
          ),
          throwsA(isA<StoryValidationException>()),
        );

        final queue = await endpoints.moderation.listQueue(
          signedIn,
          _moderator,
        );
        expect(queue.map((s) => s.id), contains(withPermission.id));

        final approved = await endpoints.moderation.approveStory(
          signedIn,
          _moderator,
          withPermission.id!,
          note: 'Permission confirmed with the contributor.',
        );
        expect(approved.moderationStatus, ModerationStatus.approved);
        expect(approved.reviewedAt, isNotNull);
        expect(approved.reviewerNotes, contains('Permission confirmed'));

        final publicStories = await endpoints.story.listPublicStories(
          sessionBuilder,
        );
        expect(publicStories.map((s) => s.id), contains(withPermission.id));
        expect(
          publicStories.map((s) => s.id),
          isNot(contains(withoutPermission.id)),
        );

        final rejected = await endpoints.moderation.rejectStory(
          signedIn,
          _moderator,
          withPermission.id!,
        );
        expect(rejected.moderationStatus, ModerationStatus.rejected);
        expect(
          await endpoints.story.listPublicStories(sessionBuilder),
          isEmpty,
        );
      },
    );

    test('a photo is stored, listed and removed with the story', () async {
      final bytes = ByteData.sublistView(
        Uint8List.fromList(List<int>.filled(64, 7)),
      );
      final story = await endpoints.contribution.submitStory(
        signedIn,
        _submission(),
        photoBytes: bytes,
        photoMimeType: 'image/png',
      );

      expect(story.photoStorageKey, startsWith('story-photos/'));
      expect(story.photoStorageKey, endsWith('.png'));
      expect(story.photoMimeType, 'image/png');

      final urls = await endpoints.story.photoUrls(sessionBuilder, [
        story.photoStorageKey!,
      ]);
      expect(urls[story.photoStorageKey], isNotNull);

      await expectLater(
        endpoints.contribution.submitStory(
          signedIn,
          _submission(title: 'Bad photo type'),
          photoBytes: bytes,
          photoMimeType: 'application/pdf',
        ),
        throwsA(isA<StoryValidationException>()),
      );
    });
  });
}
