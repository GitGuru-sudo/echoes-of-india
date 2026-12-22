/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_null_comparison

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:echoes_of_india_server/src/generated/protocol.dart'
    as _ia97dr67;
import 'package:serverpod/serverpod.dart' as _is;
import 'moderation_status.dart' as _ij1px1jx;
import 'permission_basis.dart' as _i567covx;
import 'place.dart' as _isaqapjx;
import 'story_content_type.dart' as _ibohptot;
import 'story_source_kind.dart' as _id8jjejv;

abstract class Story implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
          : _ia97dr67.Protocol().deserialize<_isaqapjx.Place>(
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
          : _is.BoolJsonExtension.fromJson(
              jsonSerialization['permissionGranted'],
            ),
      permissionGrantedAt: jsonSerialization['permissionGrantedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['permissionGrantedAt'],
            ),
      permissionStatementVersion:
          jsonSerialization['permissionStatementVersion'] as String?,
      moderationStatus: jsonSerialization['moderationStatus'] == null
          ? null
          : _ij1px1jx.ModerationStatus.fromJson(
              (jsonSerialization['moderationStatus'] as String),
            ),
      submittedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['submittedAt'],
      ),
      reviewedAt: jsonSerialization['reviewedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['reviewedAt']),
      reviewerNotes: jsonSerialization['reviewerNotes'] as String?,
      submitterUserId: jsonSerialization['submitterUserId'] as String?,
      isCuratedDemo: jsonSerialization['isCuratedDemo'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['isCuratedDemo']),
    );
  }

  static final t = StoryTable();

  static const db = StoryRepository._();

  @override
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

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Story]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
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
    DateTime? permissionGrantedAt = const _is.$UndefinedDateTime(),
    String? permissionStatementVersion,
    _ij1px1jx.ModerationStatus? moderationStatus,
    DateTime? submittedAt,
    DateTime? reviewedAt = const _is.$UndefinedDateTime(),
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

  static StoryInclude include({_isaqapjx.PlaceInclude? place}) {
    return StoryInclude._(place: place);
  }

  static StoryIncludeList includeList({
    _is.WhereExpressionBuilder<StoryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoryTable>? orderBy,
    _is.OrderByListBuilder<StoryTable>? orderByList,
    StoryInclude? include,
  }) {
    return StoryIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Story.t),
      orderByList: orderByList?.call(Story.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedStory$place extends _is.UndefinedSentinel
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
  @_is.useResult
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
    DateTime? permissionGrantedAt = const _is.$UndefinedDateTime(),
    Object? permissionStatementVersion = _Undefined,
    _ij1px1jx.ModerationStatus? moderationStatus,
    DateTime? submittedAt,
    DateTime? reviewedAt = const _is.$UndefinedDateTime(),
    Object? reviewerNotes = _Undefined,
    Object? submitterUserId = _Undefined,
    bool? isCuratedDemo,
  }) {
    return Story(
      id: id is int? ? id : this.id,
      placeId: placeId ?? this.placeId,
      place: place is _is.UndefinedSentinel ? this.place?.copyWith() : place,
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
      permissionGrantedAt: permissionGrantedAt is _is.UndefinedSentinel
          ? this.permissionGrantedAt
          : permissionGrantedAt,
      permissionStatementVersion: permissionStatementVersion is String?
          ? permissionStatementVersion
          : this.permissionStatementVersion,
      moderationStatus: moderationStatus ?? this.moderationStatus,
      submittedAt: submittedAt ?? this.submittedAt,
      reviewedAt: reviewedAt is _is.UndefinedSentinel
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

class StoryUpdateTable extends _is.UpdateTable<StoryTable> {
  StoryUpdateTable(super.table);

  _is.ColumnValue<int, int> placeId(int value) => _is.ColumnValue(
    table.placeId,
    value,
  );

  _is.ColumnValue<String, String> title(String value) => _is.ColumnValue(
    table.title,
    value,
  );

  _is.ColumnValue<String, String> excerpt(String value) => _is.ColumnValue(
    table.excerpt,
    value,
  );

  _is.ColumnValue<String, String> narrative(String value) => _is.ColumnValue(
    table.narrative,
    value,
  );

  _is.ColumnValue<String, String> eraLabel(String? value) => _is.ColumnValue(
    table.eraLabel,
    value,
  );

  _is.ColumnValue<String, String> photoStorageKey(String? value) =>
      _is.ColumnValue(
        table.photoStorageKey,
        value,
      );

  _is.ColumnValue<String, String> photoMimeType(String? value) =>
      _is.ColumnValue(
        table.photoMimeType,
        value,
      );

  _is.ColumnValue<_ibohptot.StoryContentType, _ibohptot.StoryContentType>
  contentType(_ibohptot.StoryContentType value) => _is.ColumnValue(
    table.contentType,
    value,
  );

  _is.ColumnValue<_id8jjejv.StorySourceKind, _id8jjejv.StorySourceKind>
  sourceKind(_id8jjejv.StorySourceKind value) => _is.ColumnValue(
    table.sourceKind,
    value,
  );

  _is.ColumnValue<String, String> sourceTitle(String? value) => _is.ColumnValue(
    table.sourceTitle,
    value,
  );

  _is.ColumnValue<String, String> sourceUrl(String? value) => _is.ColumnValue(
    table.sourceUrl,
    value,
  );

  _is.ColumnValue<String, String> sourceAttribution(String value) =>
      _is.ColumnValue(
        table.sourceAttribution,
        value,
      );

  _is.ColumnValue<String, String> sourceNote(String? value) => _is.ColumnValue(
    table.sourceNote,
    value,
  );

  _is.ColumnValue<String, String> contributorName(String value) =>
      _is.ColumnValue(
        table.contributorName,
        value,
      );

  _is.ColumnValue<_i567covx.PermissionBasis, _i567covx.PermissionBasis>
  permissionBasis(_i567covx.PermissionBasis value) => _is.ColumnValue(
    table.permissionBasis,
    value,
  );

  _is.ColumnValue<bool, bool> permissionGranted(bool value) => _is.ColumnValue(
    table.permissionGranted,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> permissionGrantedAt(DateTime? value) =>
      _is.ColumnValue(
        table.permissionGrantedAt,
        value,
      );

  _is.ColumnValue<String, String> permissionStatementVersion(String? value) =>
      _is.ColumnValue(
        table.permissionStatementVersion,
        value,
      );

  _is.ColumnValue<_ij1px1jx.ModerationStatus, _ij1px1jx.ModerationStatus>
  moderationStatus(_ij1px1jx.ModerationStatus value) => _is.ColumnValue(
    table.moderationStatus,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> submittedAt(DateTime value) =>
      _is.ColumnValue(
        table.submittedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> reviewedAt(DateTime? value) =>
      _is.ColumnValue(
        table.reviewedAt,
        value,
      );

  _is.ColumnValue<String, String> reviewerNotes(String? value) =>
      _is.ColumnValue(
        table.reviewerNotes,
        value,
      );

  _is.ColumnValue<String, String> submitterUserId(String? value) =>
      _is.ColumnValue(
        table.submitterUserId,
        value,
      );

  _is.ColumnValue<bool, bool> isCuratedDemo(bool value) => _is.ColumnValue(
    table.isCuratedDemo,
    value,
  );
}

class StoryTable extends _is.Table<int?> {
  StoryTable({super.tableRelation}) : super(tableName: 'story') {
    updateTable = StoryUpdateTable(this);
    placeId = _is.ColumnInt(
      'placeId',
      this,
    );
    title = _is.ColumnString(
      'title',
      this,
    );
    excerpt = _is.ColumnString(
      'excerpt',
      this,
    );
    narrative = _is.ColumnString(
      'narrative',
      this,
    );
    eraLabel = _is.ColumnString(
      'eraLabel',
      this,
    );
    photoStorageKey = _is.ColumnString(
      'photoStorageKey',
      this,
    );
    photoMimeType = _is.ColumnString(
      'photoMimeType',
      this,
    );
    contentType = _is.ColumnEnum(
      'contentType',
      this,
      _is.EnumSerialization.byName,
    );
    sourceKind = _is.ColumnEnum(
      'sourceKind',
      this,
      _is.EnumSerialization.byName,
    );
    sourceTitle = _is.ColumnString(
      'sourceTitle',
      this,
    );
    sourceUrl = _is.ColumnString(
      'sourceUrl',
      this,
    );
    sourceAttribution = _is.ColumnString(
      'sourceAttribution',
      this,
    );
    sourceNote = _is.ColumnString(
      'sourceNote',
      this,
    );
    contributorName = _is.ColumnString(
      'contributorName',
      this,
    );
    permissionBasis = _is.ColumnEnum(
      'permissionBasis',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    permissionGranted = _is.ColumnBool(
      'permissionGranted',
      this,
      hasDefault: true,
    );
    permissionGrantedAt = _is.ColumnDateTime(
      'permissionGrantedAt',
      this,
    );
    permissionStatementVersion = _is.ColumnString(
      'permissionStatementVersion',
      this,
    );
    moderationStatus = _is.ColumnEnum(
      'moderationStatus',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    submittedAt = _is.ColumnDateTime(
      'submittedAt',
      this,
    );
    reviewedAt = _is.ColumnDateTime(
      'reviewedAt',
      this,
    );
    reviewerNotes = _is.ColumnString(
      'reviewerNotes',
      this,
    );
    submitterUserId = _is.ColumnString(
      'submitterUserId',
      this,
    );
    isCuratedDemo = _is.ColumnBool(
      'isCuratedDemo',
      this,
      hasDefault: true,
    );
  }

  late final StoryUpdateTable updateTable;

  late final _is.ColumnInt placeId;

  _isaqapjx.PlaceTable? _place;

  late final _is.ColumnString title;

  late final _is.ColumnString excerpt;

  late final _is.ColumnString narrative;

  late final _is.ColumnString eraLabel;

  late final _is.ColumnString photoStorageKey;

  late final _is.ColumnString photoMimeType;

  late final _is.ColumnEnum<_ibohptot.StoryContentType> contentType;

  late final _is.ColumnEnum<_id8jjejv.StorySourceKind> sourceKind;

  late final _is.ColumnString sourceTitle;

  late final _is.ColumnString sourceUrl;

  late final _is.ColumnString sourceAttribution;

  late final _is.ColumnString sourceNote;

  late final _is.ColumnString contributorName;

  late final _is.ColumnEnum<_i567covx.PermissionBasis> permissionBasis;

  late final _is.ColumnBool permissionGranted;

  late final _is.ColumnDateTime permissionGrantedAt;

  late final _is.ColumnString permissionStatementVersion;

  late final _is.ColumnEnum<_ij1px1jx.ModerationStatus> moderationStatus;

  late final _is.ColumnDateTime submittedAt;

  late final _is.ColumnDateTime reviewedAt;

  late final _is.ColumnString reviewerNotes;

  late final _is.ColumnString submitterUserId;

  late final _is.ColumnBool isCuratedDemo;

  _isaqapjx.PlaceTable get place {
    if (_place != null) return _place!;
    _place = _is.createRelationTable(
      relationFieldName: 'place',
      field: Story.t.placeId,
      foreignField: _isaqapjx.Place.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _isaqapjx.PlaceTable(tableRelation: foreignTableRelation),
    );
    return _place!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    placeId,
    title,
    excerpt,
    narrative,
    eraLabel,
    photoStorageKey,
    photoMimeType,
    contentType,
    sourceKind,
    sourceTitle,
    sourceUrl,
    sourceAttribution,
    sourceNote,
    contributorName,
    permissionBasis,
    permissionGranted,
    permissionGrantedAt,
    permissionStatementVersion,
    moderationStatus,
    submittedAt,
    reviewedAt,
    reviewerNotes,
    submitterUserId,
    isCuratedDemo,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'place') {
      return place;
    }
    return null;
  }
}

class StoryInclude extends _is.IncludeObject {
  StoryInclude._({_isaqapjx.PlaceInclude? place}) {
    _place = place;
  }

  _isaqapjx.PlaceInclude? _place;

  @override
  Map<String, _is.Include?> get includes => {'place': _place};

  @override
  _is.Table<int?> get table => Story.t;
}

class StoryIncludeList extends _is.IncludeList {
  StoryIncludeList._({
    _is.WhereExpressionBuilder<StoryTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Story.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Story.t;
}

class StoryRepository {
  const StoryRepository._();

  final attachRow = const StoryAttachRowRepository._();

  /// Returns a list of [Story]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<Story>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoryTable>? orderBy,
    _is.OrderByListBuilder<StoryTable>? orderByList,
    _is.Transaction? transaction,
    StoryInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Story>(
      where: where?.call(Story.t),
      orderBy: orderBy?.call(Story.t),
      orderByList: orderByList?.call(Story.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Story]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `Story.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<Story>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoryTable>? orderBy,
    _is.OrderByListBuilder<StoryTable>? orderByList,
    StoryInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Story>(
      where: where?.call(Story.t),
      orderBy: orderBy?.call(Story.t),
      orderByList: orderByList?.call(Story.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Story] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<Story?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoryTable>? where,
    int? offset,
    _is.OrderByBuilder<StoryTable>? orderBy,
    _is.OrderByListBuilder<StoryTable>? orderByList,
    _is.Transaction? transaction,
    StoryInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Story>(
      where: where?.call(Story.t),
      orderBy: orderBy?.call(Story.t),
      orderByList: orderByList?.call(Story.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Story] by its [id] or null if no such row exists.
  Future<Story?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    StoryInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Story>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Story]s in the list and returns the inserted rows.
  ///
  /// The returned [Story]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Story>> insert(
    _is.DatabaseSession session,
    List<Story> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Story>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Story] and returns the inserted row.
  ///
  /// The returned [Story] will have its `id` field set.
  Future<Story> insertRow(
    _is.DatabaseSession session,
    Story row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Story>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Story]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [Story]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Story>> upsert(
    _is.DatabaseSession session,
    List<Story> rows, {
    required _is.ColumnSelections<StoryTable> conflictColumns,
    _is.ColumnSelections<StoryTable>? updateColumns,
    _is.WhereExpressionBuilder<StoryTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Story>(
      rows,
      conflictColumns: conflictColumns(Story.t),
      updateColumns: updateColumns?.call(Story.t),
      updateWhere: updateWhere?.call(Story.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Story] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [Story] will have its `id` field set.
  Future<Story?> upsertRow(
    _is.DatabaseSession session,
    Story row, {
    required _is.ColumnSelections<StoryTable> conflictColumns,
    _is.ColumnSelections<StoryTable>? updateColumns,
    _is.WhereExpressionBuilder<StoryTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Story>(
      row,
      conflictColumns: conflictColumns(Story.t),
      updateColumns: updateColumns?.call(Story.t),
      updateWhere: updateWhere?.call(Story.t),
      transaction: transaction,
    );
  }

  /// Updates all [Story]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Story>> update(
    _is.DatabaseSession session,
    List<Story> rows, {
    _is.ColumnSelections<StoryTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Story>(
      rows,
      columns: columns?.call(Story.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Story]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Story> updateRow(
    _is.DatabaseSession session,
    Story row, {
    _is.ColumnSelections<StoryTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Story>(
      row,
      columns: columns?.call(Story.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Story] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Story?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<StoryUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Story>(
      id,
      columnValues: columnValues(Story.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Story]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Story>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<StoryUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<StoryTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoryTable>? orderBy,
    _is.OrderByListBuilder<StoryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Story>(
      columnValues: columnValues(Story.t.updateTable),
      where: where(Story.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Story.t),
      orderByList: orderByList?.call(Story.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Story]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Story>> delete(
    _is.DatabaseSession session,
    List<Story> rows, {
    _is.OrderByBuilder<StoryTable>? orderBy,
    _is.OrderByListBuilder<StoryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Story>(
      rows,
      orderBy: orderBy?.call(Story.t),
      orderByList: orderByList?.call(Story.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Story].
  Future<Story> deleteRow(
    _is.DatabaseSession session,
    Story row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Story>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Story>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<StoryTable> where,
    _is.OrderByBuilder<StoryTable>? orderBy,
    _is.OrderByListBuilder<StoryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Story>(
      where: where(Story.t),
      orderBy: orderBy?.call(Story.t),
      orderByList: orderByList?.call(Story.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoryTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Story>(
      where: where?.call(Story.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Story] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<StoryTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Story>(
      where: where(Story.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class StoryAttachRowRepository {
  const StoryAttachRowRepository._();

  /// Creates a relation between the given [Story] and [Place]
  /// by setting the [Story]'s foreign key `placeId` to refer to the [Place].
  Future<void> place(
    _is.DatabaseSession session,
    Story story,
    _isaqapjx.Place place, {
    _is.Transaction? transaction,
  }) async {
    if (story.id == null) {
      throw ArgumentError.notNull('story.id');
    }
    if (place.id == null) {
      throw ArgumentError.notNull('place.id');
    }

    var $story = story.copyWith(placeId: place.id);
    await session.db.updateRow<Story>(
      $story,
      columns: [Story.t.placeId],
      transaction: transaction,
    );
  }
}
