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
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'permission_basis.dart' as _i567covx;
import 'place_category.dart' as _icvpg946;
import 'story_content_type.dart' as _ibohptot;
import 'story_source_kind.dart' as _id8jjejv;

/// A story as sent by a contributor. The server validates it, finds or
/// creates the matching place, and files the story for moderation.
abstract class StorySubmission
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  StorySubmission._({
    required this.placeTitle,
    this.neighborhood,
    required this.city,
    this.placeDescription,
    required this.latitude,
    required this.longitude,
    required this.category,
    required this.title,
    required this.excerpt,
    required this.narrative,
    this.eraLabel,
    required this.contentType,
    required this.sourceKind,
    this.sourceTitle,
    this.sourceUrl,
    required this.sourceAttribution,
    this.sourceNote,
    required this.contributorName,
    required this.permissionBasis,
    this.permissionStatementVersion,
  });

  factory StorySubmission({
    required String placeTitle,
    String? neighborhood,
    required String city,
    String? placeDescription,
    required double latitude,
    required double longitude,
    required _icvpg946.PlaceCategory category,
    required String title,
    required String excerpt,
    required String narrative,
    String? eraLabel,
    required _ibohptot.StoryContentType contentType,
    required _id8jjejv.StorySourceKind sourceKind,
    String? sourceTitle,
    String? sourceUrl,
    required String sourceAttribution,
    String? sourceNote,
    required String contributorName,
    required _i567covx.PermissionBasis permissionBasis,
    String? permissionStatementVersion,
  }) = _StorySubmissionImpl;

  factory StorySubmission.fromJson(Map<String, dynamic> jsonSerialization) {
    return StorySubmission(
      placeTitle: jsonSerialization['placeTitle'] as String,
      neighborhood: jsonSerialization['neighborhood'] as String?,
      city: jsonSerialization['city'] as String,
      placeDescription: jsonSerialization['placeDescription'] as String?,
      latitude: (jsonSerialization['latitude'] as num).toDouble(),
      longitude: (jsonSerialization['longitude'] as num).toDouble(),
      category: _icvpg946.PlaceCategory.fromJson(
        (jsonSerialization['category'] as String),
      ),
      title: jsonSerialization['title'] as String,
      excerpt: jsonSerialization['excerpt'] as String,
      narrative: jsonSerialization['narrative'] as String,
      eraLabel: jsonSerialization['eraLabel'] as String?,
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
      permissionBasis: _i567covx.PermissionBasis.fromJson(
        (jsonSerialization['permissionBasis'] as String),
      ),
      permissionStatementVersion:
          jsonSerialization['permissionStatementVersion'] as String?,
    );
  }

  String placeTitle;

  String? neighborhood;

  String city;

  String? placeDescription;

  double latitude;

  double longitude;

  _icvpg946.PlaceCategory category;

  String title;

  String excerpt;

  String narrative;

  String? eraLabel;

  _ibohptot.StoryContentType contentType;

  _id8jjejv.StorySourceKind sourceKind;

  String? sourceTitle;

  String? sourceUrl;

  String sourceAttribution;

  String? sourceNote;

  String contributorName;

  _i567covx.PermissionBasis permissionBasis;

  String? permissionStatementVersion;

  /// Returns a shallow copy of this [StorySubmission]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  StorySubmission copyWith({
    String? placeTitle,
    String? neighborhood,
    String? city,
    String? placeDescription,
    double? latitude,
    double? longitude,
    _icvpg946.PlaceCategory? category,
    String? title,
    String? excerpt,
    String? narrative,
    String? eraLabel,
    _ibohptot.StoryContentType? contentType,
    _id8jjejv.StorySourceKind? sourceKind,
    String? sourceTitle,
    String? sourceUrl,
    String? sourceAttribution,
    String? sourceNote,
    String? contributorName,
    _i567covx.PermissionBasis? permissionBasis,
    String? permissionStatementVersion,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StorySubmission',
      'placeTitle': placeTitle,
      if (neighborhood != null) 'neighborhood': neighborhood,
      'city': city,
      if (placeDescription != null) 'placeDescription': placeDescription,
      'latitude': latitude,
      'longitude': longitude,
      'category': category.toJson(),
      'title': title,
      'excerpt': excerpt,
      'narrative': narrative,
      if (eraLabel != null) 'eraLabel': eraLabel,
      'contentType': contentType.toJson(),
      'sourceKind': sourceKind.toJson(),
      if (sourceTitle != null) 'sourceTitle': sourceTitle,
      if (sourceUrl != null) 'sourceUrl': sourceUrl,
      'sourceAttribution': sourceAttribution,
      if (sourceNote != null) 'sourceNote': sourceNote,
      'contributorName': contributorName,
      'permissionBasis': permissionBasis.toJson(),
      if (permissionStatementVersion != null)
        'permissionStatementVersion': permissionStatementVersion,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StorySubmission',
      'placeTitle': placeTitle,
      if (neighborhood != null) 'neighborhood': neighborhood,
      'city': city,
      if (placeDescription != null) 'placeDescription': placeDescription,
      'latitude': latitude,
      'longitude': longitude,
      'category': category.toJson(),
      'title': title,
      'excerpt': excerpt,
      'narrative': narrative,
      if (eraLabel != null) 'eraLabel': eraLabel,
      'contentType': contentType.toJson(),
      'sourceKind': sourceKind.toJson(),
      if (sourceTitle != null) 'sourceTitle': sourceTitle,
      if (sourceUrl != null) 'sourceUrl': sourceUrl,
      'sourceAttribution': sourceAttribution,
      if (sourceNote != null) 'sourceNote': sourceNote,
      'contributorName': contributorName,
      'permissionBasis': permissionBasis.toJson(),
      if (permissionStatementVersion != null)
        'permissionStatementVersion': permissionStatementVersion,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StorySubmissionImpl extends StorySubmission {
  _StorySubmissionImpl({
    required String placeTitle,
    String? neighborhood,
    required String city,
    String? placeDescription,
    required double latitude,
    required double longitude,
    required _icvpg946.PlaceCategory category,
    required String title,
    required String excerpt,
    required String narrative,
    String? eraLabel,
    required _ibohptot.StoryContentType contentType,
    required _id8jjejv.StorySourceKind sourceKind,
    String? sourceTitle,
    String? sourceUrl,
    required String sourceAttribution,
    String? sourceNote,
    required String contributorName,
    required _i567covx.PermissionBasis permissionBasis,
    String? permissionStatementVersion,
  }) : super._(
         placeTitle: placeTitle,
         neighborhood: neighborhood,
         city: city,
         placeDescription: placeDescription,
         latitude: latitude,
         longitude: longitude,
         category: category,
         title: title,
         excerpt: excerpt,
         narrative: narrative,
         eraLabel: eraLabel,
         contentType: contentType,
         sourceKind: sourceKind,
         sourceTitle: sourceTitle,
         sourceUrl: sourceUrl,
         sourceAttribution: sourceAttribution,
         sourceNote: sourceNote,
         contributorName: contributorName,
         permissionBasis: permissionBasis,
         permissionStatementVersion: permissionStatementVersion,
       );

  /// Returns a shallow copy of this [StorySubmission]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  StorySubmission copyWith({
    String? placeTitle,
    Object? neighborhood = _Undefined,
    String? city,
    Object? placeDescription = _Undefined,
    double? latitude,
    double? longitude,
    _icvpg946.PlaceCategory? category,
    String? title,
    String? excerpt,
    String? narrative,
    Object? eraLabel = _Undefined,
    _ibohptot.StoryContentType? contentType,
    _id8jjejv.StorySourceKind? sourceKind,
    Object? sourceTitle = _Undefined,
    Object? sourceUrl = _Undefined,
    String? sourceAttribution,
    Object? sourceNote = _Undefined,
    String? contributorName,
    _i567covx.PermissionBasis? permissionBasis,
    Object? permissionStatementVersion = _Undefined,
  }) {
    return StorySubmission(
      placeTitle: placeTitle ?? this.placeTitle,
      neighborhood: neighborhood is String? ? neighborhood : this.neighborhood,
      city: city ?? this.city,
      placeDescription: placeDescription is String?
          ? placeDescription
          : this.placeDescription,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      category: category ?? this.category,
      title: title ?? this.title,
      excerpt: excerpt ?? this.excerpt,
      narrative: narrative ?? this.narrative,
      eraLabel: eraLabel is String? ? eraLabel : this.eraLabel,
      contentType: contentType ?? this.contentType,
      sourceKind: sourceKind ?? this.sourceKind,
      sourceTitle: sourceTitle is String? ? sourceTitle : this.sourceTitle,
      sourceUrl: sourceUrl is String? ? sourceUrl : this.sourceUrl,
      sourceAttribution: sourceAttribution ?? this.sourceAttribution,
      sourceNote: sourceNote is String? ? sourceNote : this.sourceNote,
      contributorName: contributorName ?? this.contributorName,
      permissionBasis: permissionBasis ?? this.permissionBasis,
      permissionStatementVersion: permissionStatementVersion is String?
          ? permissionStatementVersion
          : this.permissionStatementVersion,
    );
  }
}
