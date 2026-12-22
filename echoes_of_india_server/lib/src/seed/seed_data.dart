import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart' as api;
import 'catalog_story.dart' as catalog;
import 'demo_stories.dart';

/// Inserts the curated Delhi demo places and stories when the database is
/// empty. Safe to call on every boot: it does nothing once places exist.
Future<int> seedDemoData(Session session) async {
  final existing = await api.Place.db.count(session);
  if (existing > 0) {
    return 0;
  }

  final now = DateTime.now().toUtc();
  final stories = buildMockStories();
  var inserted = 0;

  for (final (index, source) in stories.indexed) {
    final submittedAt = now.subtract(Duration(hours: 6 + index * 5));

    final place = await api.Place.db.insertRow(
      session,
      api.Place(
        title: source.placeName,
        neighborhood: source.neighbourhood,
        city: source.city,
        description:
            '${source.placeName} in ${source.neighbourhood}, ${source.city}. '
            'A ${catalog.placeCategoryLabel(source.category).toLowerCase()} place.',
        latitude: source.latitude,
        longitude: source.longitude,
        category: _category(source.category),
        isCuratedDemo: true,
        createdAt: submittedAt,
      ),
    );

    final permissionBasis = _permission(source.provenance.permission);
    final permissionGranted = permissionBasis != api.PermissionBasis.unclear;
    final status = _status(source.provenance.reviewStatus);

    await api.Story.db.insertRow(
      session,
      api.Story(
        placeId: place.id!,
        title: source.title,
        excerpt: source.excerpt,
        narrative: source.body,
        eraLabel: source.eraLabel,
        contentType: _contentType(source.kind),
        sourceKind: _sourceKind(source.provenance.attribution.form),
        sourceTitle: source.provenance.attribution.sourceName,
        sourceAttribution: source.provenance.attribution.attributedTo,
        sourceNote: source.provenance.attribution.note,
        contributorName: source.contributorName,
        permissionBasis: permissionBasis,
        permissionGranted: permissionGranted,
        permissionGrantedAt: permissionGranted ? submittedAt : null,
        permissionStatementVersion: 'demo-v1',
        moderationStatus: status,
        submittedAt: submittedAt,
        reviewedAt: status == api.ModerationStatus.pending
            ? null
            : submittedAt.add(const Duration(hours: 2)),
        reviewerNotes: source.provenance.reviewNote,
        isCuratedDemo: true,
      ),
    );
    inserted++;
  }

  return inserted;
}

api.PlaceCategory _category(catalog.PlaceCategory category) {
  return switch (category) {
    catalog.PlaceCategory.heritage => api.PlaceCategory.heritage,
    catalog.PlaceCategory.markets => api.PlaceCategory.markets,
    catalog.PlaceCategory.food => api.PlaceCategory.food,
    catalog.PlaceCategory.crafts => api.PlaceCategory.crafts,
    catalog.PlaceCategory.streets => api.PlaceCategory.streets,
    catalog.PlaceCategory.community => api.PlaceCategory.community,
  };
}

api.StoryContentType _contentType(catalog.StoryKind kind) {
  return switch (kind) {
    catalog.StoryKind.documentedHistory =>
      api.StoryContentType.historicalReference,
    catalog.StoryKind.folklore => api.StoryContentType.folklore,
    catalog.StoryKind.communityMemory => api.StoryContentType.communityMemory,
  };
}

api.StorySourceKind _sourceKind(catalog.SourceForm form) {
  return switch (form) {
    catalog.SourceForm.archive => api.StorySourceKind.historicalRecord,
    catalog.SourceForm.publication => api.StorySourceKind.publication,
    catalog.SourceForm.oralTradition => api.StorySourceKind.oralTradition,
    catalog.SourceForm.personalMemory => api.StorySourceKind.personalMemory,
    catalog.SourceForm.illustrative => api.StorySourceKind.illustrativeDemo,
  };
}

api.PermissionBasis _permission(catalog.PublishPermission permission) {
  return switch (permission) {
    catalog.PublishPermission.contributorGranted =>
      api.PermissionBasis.contributorGranted,
    catalog.PublishPermission.rightsHolderGranted =>
      api.PermissionBasis.rightsHolderGranted,
    catalog.PublishPermission.publicDomain => api.PermissionBasis.publicDomain,
    catalog.PublishPermission.unclear => api.PermissionBasis.unclear,
  };
}

api.ModerationStatus _status(catalog.ReviewStatus status) {
  return switch (status) {
    catalog.ReviewStatus.pending => api.ModerationStatus.pending,
    catalog.ReviewStatus.approved => api.ModerationStatus.approved,
    catalog.ReviewStatus.rejected => api.ModerationStatus.rejected,
  };
}
