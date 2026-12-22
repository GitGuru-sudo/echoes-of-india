import 'package:echoes_of_india_client/echoes_of_india_client.dart';
import 'package:echoes_of_india/core/labels.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('story content type wording', () {
    test('folklore is always described as an attributed account', () {
      expect(contentTypeLabel(StoryContentType.folklore), 'Folklore');
      expect(
        contentTypeMeaning(StoryContentType.folklore),
        contains('attributed'),
      );
      expect(
        contentTypeMeaning(StoryContentType.folklore),
        contains('not a verified historical record'),
      );
      expect(
        contentTypeMeaning(StoryContentType.communityMemory),
        contains('lived'),
      );
    });

    test('contributors cannot choose the invented demo source kind', () {
      expect(
        contributorSourceKinds,
        isNot(contains(StorySourceKind.illustrativeDemo)),
      );
      expect(contributorSourceKinds, hasLength(4));
    });
  });

  group('provenance wording keeps the three questions separate', () {
    test('approval is a publishing decision, never factual verification', () {
      expect(
        moderationMeaning(ModerationStatus.approved),
        contains('not a finding'),
      );
      expect(
        moderationMeaning(ModerationStatus.pending),
        contains('not visible'),
      );
      expect(
        moderationMeaning(ModerationStatus.rejected),
        contains('not a verdict'),
      );
    });

    test('unclear permission can never be summarised as publishable', () {
      expect(
        permissionSummary(PermissionBasis.unclear, false),
        'Permission not established — cannot be published',
      );
      // Even if the flag were wrongly true, an unclear basis is not enough.
      expect(
        permissionSummary(PermissionBasis.unclear, true),
        contains('cannot be published'),
      );
      expect(
        permissionSummary(PermissionBasis.contributorGranted, true),
        contains('Permission recorded'),
      );
      expect(
        permissionSummary(PermissionBasis.contributorGranted, false),
        contains('cannot be published'),
      );
    });

    test(
      'permission meaning says it is about the right to share, not truth',
      () {
        expect(
          permissionMeaning(PermissionBasis.contributorGranted),
          contains('says nothing about whether the account is true'),
        );
        expect(
          permissionMeaning(PermissionBasis.publicDomain),
          contains('Attribution is still required'),
        );
      },
    );
  });

  group('geography helpers', () {
    test(
      'distanceMeters measures the real distance between two Delhi places',
      () {
        // Humayun's Tomb to India Gate is roughly 2.8 km.
        final meters = distanceMeters(28.5933, 77.2507, 28.6129, 77.2295);
        expect(meters, greaterThan(2500));
        expect(meters, lessThan(3200));
        expect(
          distanceMeters(28.5933, 77.2507, 28.5933, 77.2507),
          closeTo(0, 0.001),
        );
      },
    );

    test(
      'offsetLatLng moves about the requested distance in every direction',
      () {
        for (final bearing in [0.0, 45.0, 90.0, 180.0, 270.0]) {
          final point = offsetLatLng(28.6129, 77.2295, 50, bearing);
          final back = distanceMeters(
            28.6129,
            77.2295,
            point.latitude,
            point.longitude,
          );
          expect(back, closeTo(50, 0.6), reason: 'bearing $bearing');
        }
      },
    );

    test('formatting helpers read naturally at every scale', () {
      expect(formatDistance(8.25), '8.3 m');
      expect(formatDistance(42.4), '42 m');
      expect(formatDistance(1400), '1.40 km');
      expect(formatDistance(12400), '12.4 km');
      expect(formatRadius(50), '50 m');
      expect(formatRadius(1000), '1 km');
      expect(formatRadius(1500), '1.5 km');
      expect(formatCoordinates(28.6129, 77.2295), '28.6129° N, 77.2295° E');
      expect(formatCoordinates(-33.86, -151.2), '33.8600° S, 151.2000° W');
    });
  });
}
