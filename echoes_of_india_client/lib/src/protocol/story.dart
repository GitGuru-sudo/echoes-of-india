/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:echoes_of_india_client/src/protocol/protocol.dart' as _iijz6om6;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'moderation_status.dart' as _ij1px1jx;
import 'permission_basis.dart' as _i567covx;
import 'place.dart' as _isaqapjx;
import 'story_content_type.dart' as _ibohptot;
import 'story_source_kind.dart' as _id8jjejv;

abstract class Story
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Story._({
    this.id,
    required this.placeId,
    this.place,
    required this.title,
    required this.excerpt,
    required this.narrative,
    this.eraLabel,
    this.photoStorageKey,
    this.photoMimeType,
    required this.contentType,
    required this.sourceKind,
    this.sourceTitle,
    this.sourceUrl,
    required this.sourceAttribution,
    this.sourceNote,
    required this.contributorName,
    _i567covx.PermissionBasis? permissionBasis,
    bool? permissionGranted,
    this.permissionGrantedAt,
    this.permissionStatementVersion,
    _ij1px1jx.ModerationStatus? moderationStatus,
    required this.submittedAt,
    this.reviewedAt,
    this.reviewerNotes,
    this.submitterUserId,
    bool? isCuratedDemo,
  }) : permissionBasis = permissionBasis ?? _i567covx.PermissionBasis.unclear,
       permissionGranted = permissionGranted ?? false,
       moderationStatus =
           moderationStatus ?? _ij1px1jx.ModerationStatus.pending,
       isCuratedDemo = isCuratedDemo ?? false;

  factory Story({
    int? id,
    required int placeId,
    _isaqapjx.Place? place,
    required String title,
    required String excerpt,
    required String narrative,
    String? eraLabel,
    String? photoStorageKey,
    String? photoMimeType,
    required _ibohptot.StoryContentType contentType,
    required _id8jjejv.StorySourceKind sourceKind,
    String? sourceTitle,
    String? sourceUrl,
    required String sourceAttribution,
    String? sourceNote,
    required String contributorName,
    _i567covx.PermissionBasis? permissionBasis,
    bool? permissionGranted,
    DateTime? permissionGrantedAt,
    String? permissionStatementVersion,
    _ij1px1jx.ModerationStatus? moderationStatus,
    required DateTime submittedAt,
    DateTime? reviewedAt,
    String? reviewerNotes,
    String? submitterUserId,
    bool? isCuratedDemo,
  }) = _StoryImpl;

  factory Story.fromJson(Map<String, dynamic> jsonSerialization) {
    return Story(
      id: jsonSerialization['id'] as int?,
      placeId: jsonSerialization['placeId'] as int,
      place: jsonSerialization['place'] == null
          ? null
          : _iijz6om6.Protocol().deserialize<_isaqapjx.Place>(
              jsonSerialization['place'],
            ),
      title: jsonSerialization['title'] as String,
      excerpt: jsonSerialization['excerpt'] as String,
      narrative: jsonSerialization['narrative'] as String,
      eraLabel: jsonSerialization['eraLabel'] as String?,
      photoStorageKey: jsonSerialization['photoStorageKey'] as String?,
      photoMimeType: jsonSerialization['photoMimeType'] as String?,
      contentType: _ibohptot.StoryContentType.fromJson(
        (jsonSerialization['contentType'] as String),
      ),
      sourceKind: _id8jjejv.StorySourceKind.fromJson(
        (jsonSerialization['sourceKind'] as String),
      ),
      sourceTitle: jsonSerialization['sourceTitle'] as String?,
      sourceUrl: jsonSerialization['sourceUrl'] as String?,
      sourceAttribution: jsonSerialization['sourceAttribution'] as String,
      sourceNote: jsonSerialization['sourceNote'] as String?,
      contributorName: jsonSerialization['contributorName'] as String,
      permissionBasis: jsonSerialization['permissionBasis'] == null
          ? null
          : _i567covx.PermissionBasis.fromJson(
              (jsonSerialization['permissionBasis'] as String),
            ),
      permissionGranted: jsonSerialization['permissionGranted'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(
              jsonSerialization['permissionGranted'],
            ),
      permissionGrantedAt: jsonSerialization['permissionGrantedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['permissionGrantedAt'],
            ),
      permissionStatementVersion:
          jsonSerialization['permissionStatementVersion'] as String?,
      moderationStatus: jsonSerialization['moderationStatus'] == null
          ? null
          : _ij1px1jx.ModerationStatus.fromJson(
              (jsonSerialization['moderationStatus'] as String),
            ),
      submittedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['submittedAt'],
      ),
      reviewedAt: jsonSerialization['reviewedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['reviewedAt'],
            ),
      reviewerNotes: jsonSerialization['reviewerNotes'] as String?,
      submitterUserId: jsonSerialization['submitterUserId'] as String?,
      isCuratedDemo: jsonSerialization['isCuratedDemo'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isCuratedDemo']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int placeId;

  _isaqapjx.Place? place;

  String title;

  String excerpt;

  String narrative;

  String? eraLabel;

  String? photoStorageKey;

  String? photoMimeType;

  _ibohptot.StoryContentType contentType;

  _id8jjejv.StorySourceKind sourceKind;

  String? sourceTitle;

  String? sourceUrl;

  String sourceAttribution;

  String? sourceNote;

  String contributorName;

  _i567covx.PermissionBasis permissionBasis;

  bool permissionGranted;

  DateTime? permissionGrantedAt;

  String? permissionStatementVersion;

  _ij1px1jx.ModerationStatus moderationStatus;

  DateTime submittedAt;

  DateTime? reviewedAt;

  String? reviewerNotes;

  String? submitterUserId;

  bool isCuratedDemo;

  /// Returns a shallow copy of this [Story]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Story copyWith({
    int? id,
    int? placeId,
    _isaqapjx.Place? place = const _UndefinedStory$place(),
    String? title,
    String? excerpt,
    String? narrative,
    String? eraLabel,
    String? photoStorageKey,
    String? photoMimeType,
    _ibohptot.StoryContentType? contentType,
    _id8jjejv.StorySourceKind? sourceKind,
    String? sourceTitle,
    String? sourceUrl,
    String? sourceAttribution,
    String? sourceNote,
    String? contributorName,
    _i567covx.PermissionBasis? permissionBasis,
    bool? permissionGranted,
    DateTime? permissionGrantedAt = const _isc.$UndefinedDateTime(),
    String? permissionStatementVersion,
    _ij1px1jx.ModerationStatus? moderationStatus,
    DateTime? submittedAt,
    DateTime? reviewedAt = const _isc.$UndefinedDateTime(),
    String? reviewerNotes,
    String? submitterUserId,
    bool? isCuratedDemo,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Story',
      if (id != null) 'id': id,
      'placeId': placeId,
      if (place != null) 'place': place?.toJson(),
      'title': title,
      'excerpt': excerpt,
      'narrative': narrative,
      if (eraLabel != null) 'eraLabel': eraLabel,
      if (photoStorageKey != null) 'photoStorageKey': photoStorageKey,
      if (photoMimeType != null) 'photoMimeType': photoMimeType,
      'contentType': contentType.toJson(),
      'sourceKind': sourceKind.toJson(),
      if (sourceTitle != null) 'sourceTitle': sourceTitle,
      if (sourceUrl != null) 'sourceUrl': sourceUrl,
      'sourceAttribution': sourceAttribution,
      if (sourceNote != null) 'sourceNote': sourceNote,
      'contributorName': contributorName,
      'permissionBasis': permissionBasis.toJson(),
      'permissionGranted': permissionGranted,
      if (permissionGrantedAt != null)
        'permissionGrantedAt': permissionGrantedAt?.toJson(),
      if (permissionStatementVersion != null)
        'permissionStatementVersion': permissionStatementVersion,
      'moderationStatus': moderationStatus.toJson(),
      'submittedAt': submittedAt.toJson(),
      if (reviewedAt != null) 'reviewedAt': reviewedAt?.toJson(),
      if (reviewerNotes != null) 'reviewerNotes': reviewerNotes,
      if (submitterUserId != null) 'submitterUserId': submitterUserId,
      'isCuratedDemo': isCuratedDemo,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Story',
      if (id != null) 'id': id,
      'placeId': placeId,
      if (place != null) 'place': place?.toJsonForProtocol(),
      'title': title,
      'excerpt': excerpt,
      'narrative': narrative,
      if (eraLabel != null) 'eraLabel': eraLabel,
      if (photoStorageKey != null) 'photoStorageKey': photoStorageKey,
      if (photoMimeType != null) 'photoMimeType': photoMimeType,
      'contentType': contentType.toJson(),
      'sourceKind': sourceKind.toJson(),
      if (sourceTitle != null) 'sourceTitle': sourceTitle,
      if (sourceUrl != null) 'sourceUrl': sourceUrl,
      'sourceAttribution': sourceAttribution,
      if (sourceNote != null) 'sourceNote': sourceNote,
      'contributorName': contributorName,
      'permissionBasis': permissionBasis.toJson(),
      'permissionGranted': permissionGranted,
      if (permissionGrantedAt != null)
        'permissionGrantedAt': permissionGrantedAt?.toJson(),
      if (permissionStatementVersion != null)
        'permissionStatementVersion': permissionStatementVersion,
      'moderationStatus': moderationStatus.toJson(),
      'submittedAt': submittedAt.toJson(),
      if (reviewedAt != null) 'reviewedAt': reviewedAt?.toJson(),
      if (reviewerNotes != null) 'reviewerNotes': reviewerNotes,
      if (submitterUserId != null) 'submitterUserId': submitterUserId,
      'isCuratedDemo': isCuratedDemo,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedStory$place extends _isc.UndefinedSentinel
    implements _isaqapjx.Place {
  const _UndefinedStory$place();
}

class _StoryImpl extends Story {
  _StoryImpl({
    int? id,
    required int placeId,
    _isaqapjx.Place? place,
    required String title,
    required String excerpt,
    required String narrative,
    String? eraLabel,
    String? photoStorageKey,
    String? photoMimeType,
    required _ibohptot.StoryContentType contentType,
    required _id8jjejv.StorySourceKind sourceKind,
    String? sourceTitle,
    String? sourceUrl,
    required String sourceAttribution,
    String? sourceNote,
    required String contributorName,
    _i567covx.PermissionBasis? permissionBasis,
    bool? permissionGranted,
    DateTime? permissionGrantedAt,
    String? permissionStatementVersion,
    _ij1px1jx.ModerationStatus? moderationStatus,
    required DateTime submittedAt,
    DateTime? reviewedAt,
    String? reviewerNotes,
    String? submitterUserId,
    bool? isCuratedDemo,
  }) : super._(
         id: id,
         placeId: placeId,
         place: place,
         title: title,
         excerpt: excerpt,
         narrative: narrative,
         eraLabel: eraLabel,
         photoStorageKey: photoStorageKey,
         photoMimeType: photoMimeType,
         contentType: contentType,
         sourceKind: sourceKind,
         sourceTitle: sourceTitle,
         sourceUrl: sourceUrl,
         sourceAttribution: sourceAttribution,
         sourceNote: sourceNote,
         contributorName: contributorName,
         permissionBasis: permissionBasis,
         permissionGranted: permissionGranted,
         permissionGrantedAt: permissionGrantedAt,
         permissionStatementVersion: permissionStatementVersion,
         moderationStatus: moderationStatus,
         submittedAt: submittedAt,
         reviewedAt: reviewedAt,
         reviewerNotes: reviewerNotes,
         submitterUserId: submitterUserId,
         isCuratedDemo: isCuratedDemo,
       );

  /// Returns a shallow copy of this [Story]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Story copyWith({
    Object? id = _Undefined,
    int? placeId,
    _isaqapjx.Place? place = const _UndefinedStory$place(),
    String? title,
    String? excerpt,
    String? narrative,
    Object? eraLabel = _Undefined,
    Object? photoStorageKey = _Undefined,
    Object? photoMimeType = _Undefined,
    _ibohptot.StoryContentType? contentType,
    _id8jjejv.StorySourceKind? sourceKind,
    Object? sourceTitle = _Undefined,
    Object? sourceUrl = _Undefined,
    String? sourceAttribution,
    Object? sourceNote = _Undefined,
    String? contributorName,
    _i567covx.PermissionBasis? permissionBasis,
    bool? permissionGranted,
    DateTime? permissionGrantedAt = const _isc.$UndefinedDateTime(),
    Object? permissionStatementVersion = _Undefined,
    _ij1px1jx.ModerationStatus? moderationStatus,
    DateTime? submittedAt,
    DateTime? reviewedAt = const _isc.$UndefinedDateTime(),
    Object? reviewerNotes = _Undefined,
    Object? submitterUserId = _Undefined,
    bool? isCuratedDemo,
  }) {
    return Story(
      id: id is int? ? id : this.id,
      placeId: placeId ?? this.placeId,
      place: place is _isc.UndefinedSentinel ? this.place?.copyWith() : place,
      title: title ?? this.title,
      excerpt: excerpt ?? this.excerpt,
      narrative: narrative ?? this.narrative,
      eraLabel: eraLabel is String? ? eraLabel : this.eraLabel,
      photoStorageKey: photoStorageKey is String?
          ? photoStorageKey
          : this.photoStorageKey,
      photoMimeType: photoMimeType is String?
          ? photoMimeType
          : this.photoMimeType,
      contentType: contentType ?? this.contentType,
      sourceKind: sourceKind ?? this.sourceKind,
      sourceTitle: sourceTitle is String? ? sourceTitle : this.sourceTitle,
      sourceUrl: sourceUrl is String? ? sourceUrl : this.sourceUrl,
      sourceAttribution: sourceAttribution ?? this.sourceAttribution,
      sourceNote: sourceNote is String? ? sourceNote : this.sourceNote,
      contributorName: contributorName ?? this.contributorName,
      permissionBasis: permissionBasis ?? this.permissionBasis,
      permissionGranted: permissionGranted ?? this.permissionGranted,
      permissionGrantedAt: permissionGrantedAt is _isc.UndefinedSentinel
          ? this.permissionGrantedAt
          : permissionGrantedAt,
      permissionStatementVersion: permissionStatementVersion is String?
          ? permissionStatementVersion
          : this.permissionStatementVersion,
      moderationStatus: moderationStatus ?? this.moderationStatus,
      submittedAt: submittedAt ?? this.submittedAt,
      reviewedAt: reviewedAt is _isc.UndefinedSentinel
          ? this.reviewedAt
          : reviewedAt,
      reviewerNotes: reviewerNotes is String?
          ? reviewerNotes
          : this.reviewerNotes,
      submitterUserId: submitterUserId is String?
          ? submitterUserId
          : this.submitterUserId,
      isCuratedDemo: isCuratedDemo ?? this.isCuratedDemo,
    );
  }
}
