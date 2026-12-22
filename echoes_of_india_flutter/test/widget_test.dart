import 'package:echoes_of_india_client/echoes_of_india_client.dart';
import 'package:echoes_of_india/core/theme.dart';
import 'package:echoes_of_india/widgets/provenance_card.dart';
import 'package:echoes_of_india/widgets/story_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Story _story({
  ModerationStatus status = ModerationStatus.approved,
  PermissionBasis basis = PermissionBasis.contributorGranted,
  bool permissionGranted = true,
  StoryContentType contentType = StoryContentType.communityMemory,
  StorySourceKind sourceKind = StorySourceKind.personalMemory,
}) {
  final now = DateTime.utc(2026, 12, 21, 10, 30);
  return Story(
    id: 42,
    placeId: 1,
    place: Place(
      id: 1,
      title: 'Lodi Gardens',
      neighborhood: 'Lodi Estate',
      city: 'Delhi',
      description: 'A public park with medieval tombs.',
      latitude: 28.5931,
      longitude: 77.2197,
      category: PlaceCategory.heritage,
      createdAt: now,
    ),
    title: 'The bench under the neem tree',
    excerpt:
        'A short summary shown on story cards and at the top of the story.',
    narrative:
        'First paragraph of the account.\n\nSecond paragraph of the account.',
    contentType: contentType,
    sourceKind: sourceKind,
    sourceTitle: 'Family album',
    sourceAttribution: 'Told by my grandmother',
    contributorName: 'Asha',
    permissionBasis: basis,
    permissionGranted: permissionGranted,
    permissionGrantedAt: permissionGranted ? now : null,
    moderationStatus: status,
    submittedAt: now,
    reviewedAt: status == ModerationStatus.pending ? null : now,
    reviewerNotes: status == ModerationStatus.rejected
        ? 'Please confirm photo rights.'
        : null,
    isCuratedDemo: false,
  );
}

Future<void> _pumpScroll(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: EchoTheme.light(),
      home: Scaffold(
        body: SingleChildScrollView(
          child: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'provenance card shows source, review and permission separately',
    (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1400, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await _pumpScroll(tester, ProvenanceCard(story: _story()));

      expect(find.text('STORY PROVENANCE'), findsOneWidget);
      expect(find.text('SOURCE & ATTRIBUTION'), findsOneWidget);
      expect(find.text('EDITORIAL REVIEW'), findsOneWidget);
      expect(find.text('PERMISSION TO PUBLISH'), findsOneWidget);

      // Source details.
      expect(find.text('Family album'), findsOneWidget);
      expect(find.text('Told by my grandmother'), findsOneWidget);

      // Review is a publishing decision, not verification.
      expect(find.text('Approved to publish'), findsOneWidget);
      expect(find.text('Publishing decision recorded'), findsOneWidget);

      // Permission is recorded separately.
      expect(find.text('Contributor grants permission'), findsOneWidget);
      expect(find.text('Permission recorded'), findsOneWidget);
    },
  );

  testWidgets(
    'pending story with unclear permission says it cannot be published',
    (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1400, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await _pumpScroll(
        tester,
        ProvenanceCard(
          story: _story(
            status: ModerationStatus.pending,
            basis: PermissionBasis.unclear,
            permissionGranted: false,
          ),
        ),
      );

      expect(find.text('Pending review'), findsOneWidget);
      expect(find.text('Not yet decided'), findsOneWidget);
      expect(find.text('Permission not established'), findsOneWidget);
      expect(find.text('Cannot be published yet'), findsOneWidget);
    },
  );

  testWidgets('folklore is labelled as an attributed account', (tester) async {
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await _pumpScroll(
      tester,
      ProvenanceCard(
        story: _story(contentType: StoryContentType.folklore),
      ),
    );

    expect(find.textContaining('attributed'), findsWidgets);
    expect(
      find.textContaining('not a verified historical record'),
      findsOneWidget,
    );
  });

  testWidgets(
    'story card shows title, excerpt and moderation chip when asked',
    (
      tester,
    ) async {
      await _pumpScroll(
        tester,
        StoryCard(
          story: _story(status: ModerationStatus.pending),
          showStatus: true,
        ),
      );

      expect(find.text('The bench under the neem tree'), findsOneWidget);
      expect(
        find.text(
          'A short summary shown on story cards and at the top of the story.',
        ),
        findsOneWidget,
      );
      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('Community memory'), findsOneWidget);
    },
  );

  testWidgets('story card hides the moderation chip by default', (
    tester,
  ) async {
    await _pumpScroll(
      tester,
      StoryCard(story: _story(status: ModerationStatus.pending)),
    );

    expect(find.text('The bench under the neem tree'), findsOneWidget);
    expect(find.text('Pending'), findsNothing);
  });
}
