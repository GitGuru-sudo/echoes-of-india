import 'dart:typed_data';

/// What kind of account this is.
///
/// Kept separate from review status and from permission to publish.
/// A folklore label does not become "history" because an editor approves it.
enum StoryKind {
  documentedHistory,
  folklore,
  communityMemory,
}

/// What sort of place the story is about. Separate from [StoryKind].
enum PlaceCategory { heritage, markets, food, crafts, streets, community }

String placeCategoryLabel(PlaceCategory category) {
  return switch (category) {
    PlaceCategory.heritage => 'Heritage sites',
    PlaceCategory.markets => 'Markets and old shops',
    PlaceCategory.food => 'Food culture',
    PlaceCategory.crafts => 'Art and crafts',
    PlaceCategory.streets => 'Streets and hidden corners',
    PlaceCategory.community => 'Community and oral history',
  };
}

/// Where the wording was drawn from.
enum SourceForm {
  archive,
  publication,
  oralTradition,
  personalMemory,

  /// Invented demo text. Nobody told or recorded it.
  illustrative,
}

/// An editor's publishing decision.
///
/// This is not a judgement that the story is historically accurate.
enum ReviewStatus { pending, approved, rejected }

/// Whether Echoes of India has a clear right to show the story publicly.
enum PublishPermission {
  contributorGranted,
  rightsHolderGranted,
  publicDomain,
  unclear,
}

class Attribution {
  const Attribution({
    required this.sourceName,
    required this.form,
    required this.attributedTo,
    required this.note,
  });

  final String sourceName;
  final SourceForm form;
  final String attributedTo;
  final String note;
}

class Provenance {
  const Provenance({
    required this.attribution,
    required this.reviewStatus,
    required this.reviewNote,
    required this.permission,
    required this.permissionNote,
  });

  final Attribution attribution;
  final ReviewStatus reviewStatus;
  final String reviewNote;
  final PublishPermission permission;
  final String permissionNote;

  Provenance copyWith({
    ReviewStatus? reviewStatus,
    String? reviewNote,
  }) {
    return Provenance(
      attribution: attribution,
      reviewStatus: reviewStatus ?? this.reviewStatus,
      reviewNote: reviewNote ?? this.reviewNote,
      permission: permission,
      permissionNote: permissionNote,
    );
  }
}

class Story {
  const Story({
    required this.id,
    required this.title,
    required this.placeName,
    required this.neighbourhood,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.excerpt,
    required this.body,
    required this.kind,
    required this.eraLabel,
    required this.provenance,
    required this.contributorName,
    this.imageAsset,
    this.imageCredit,
    this.localPhoto,
    this.createdInSession = false,
    this.isSample = false,
    this.category = PlaceCategory.heritage,
  });

  final String id;
  final String title;
  final String placeName;
  final String neighbourhood;
  final String city;
  final double latitude;
  final double longitude;
  final String excerpt;
  final String body;
  final StoryKind kind;
  final String eraLabel;
  final Provenance provenance;
  final String contributorName;
  final String? imageAsset;
  final String? imageCredit;
  final Uint8List? localPhoto;

  /// True when the visitor added this story during the current app session.
  final bool createdInSession;

  /// True for records written to demonstrate the interface.
  final bool isSample;

  final PlaceCategory category;

  bool get isPublic =>
      provenance.reviewStatus == ReviewStatus.approved &&
      provenance.permission != PublishPermission.unclear;

  Story copyWith({Provenance? provenance}) {
    return Story(
      id: id,
      title: title,
      placeName: placeName,
      neighbourhood: neighbourhood,
      city: city,
      latitude: latitude,
      longitude: longitude,
      excerpt: excerpt,
      body: body,
      kind: kind,
      eraLabel: eraLabel,
      provenance: provenance ?? this.provenance,
      contributorName: contributorName,
      imageAsset: imageAsset,
      imageCredit: imageCredit,
      localPhoto: localPhoto,
      createdInSession: createdInSession,
      isSample: isSample,
      category: category,
    );
  }
}

String storyKindLabel(StoryKind kind) {
  return switch (kind) {
    StoryKind.documentedHistory => 'Documented history',
    StoryKind.folklore => 'Folklore',
    StoryKind.communityMemory => 'Community memory',
  };
}

String storyKindMeaning(StoryKind kind) {
  return switch (kind) {
    StoryKind.documentedHistory =>
      'Drawn from a named historical or archival source. The account can still be incomplete or debated.',
    StoryKind.folklore =>
      'A traditional tale told about this place. It is cultural memory, not a verified historical record.',
    StoryKind.communityMemory =>
      'A personal or neighbourhood memory. It reflects lived experience, not an official history.',
  };
}

String sourceFormLabel(SourceForm form) {
  return switch (form) {
    SourceForm.archive => 'Archive or site record',
    SourceForm.publication => 'Published work',
    SourceForm.oralTradition => 'Oral tradition',
    SourceForm.personalMemory => 'Personal memory',
    SourceForm.illustrative => 'Invented sample',
  };
}

String reviewStatusLabel(ReviewStatus status) {
  return switch (status) {
    ReviewStatus.pending => 'Pending review',
    ReviewStatus.approved => 'Approved to publish',
    ReviewStatus.rejected => 'Held back',
  };
}

String reviewStatusMeaning(ReviewStatus status) {
  return switch (status) {
    ReviewStatus.pending =>
      'An editor has not yet decided whether this story may appear on the public map.',
    ReviewStatus.approved =>
      'An editor approved this story for publication. That is a publishing decision. It is not a finding that the account is historically accurate.',
    ReviewStatus.rejected =>
      'An editor held this story back. That can be about permission, clarity or fit. It is not a verdict on the past.',
  };
}

String permissionLabel(PublishPermission permission) {
  return switch (permission) {
    PublishPermission.contributorGranted => 'Contributor grants permission',
    PublishPermission.rightsHolderGranted => 'Rights holder grants permission',
    PublishPermission.publicDomain => 'Public-domain source',
    PublishPermission.unclear => 'Permission not yet clear',
  };
}

String permissionMeaning(PublishPermission permission) {
  return switch (permission) {
    PublishPermission.contributorGranted =>
      'The person submitting the story says they have the right to share this wording.',
    PublishPermission.rightsHolderGranted =>
      'Permission is recorded from a named rights holder, separate from the editor’s review.',
    PublishPermission.publicDomain =>
      'The source is public-domain or openly licensed. Echoes of India still attributes it.',
    PublishPermission.unclear =>
      'The right to publish is not established. The story stays off the public map until it is.',
  };
}
