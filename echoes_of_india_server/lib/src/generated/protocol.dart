/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:echoes_of_india_server/src/generated/story.dart' as _i84qurp5;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import 'moderation_status.dart' as _ij1px1jx;
import 'permission_basis.dart' as _i567covx;
import 'place.dart' as _isaqapjx;
import 'place_category.dart' as _icvpg946;
import 'story.dart' as _ixuwv6na;
import 'story_content_type.dart' as _ibohptot;
import 'story_source_kind.dart' as _id8jjejv;
import 'story_submission.dart' as _id867pwv;
import 'story_validation_exception.dart' as _ie0avf7g;
export 'moderation_status.dart';
export 'permission_basis.dart';
export 'place.dart';
export 'place_category.dart';
export 'story.dart';
export 'story_content_type.dart';
export 'story_source_kind.dart';
export 'story_submission.dart';
export 'story_validation_exception.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_ij1px1jx.ModerationStatus>,
          _is.getType<_i567covx.PermissionBasis>,
          _is.getType<_isaqapjx.Place>,
          _is.getType<_icvpg946.PlaceCategory>,
          _is.getType<_ixuwv6na.Story>,
          _is.getType<_ibohptot.StoryContentType>,
          _is.getType<_id8jjejv.StorySourceKind>,
          _is.getType<_id867pwv.StorySubmission>,
          _is.getType<_ie0avf7g.StoryValidationException>,
          _is.getType<_ij1px1jx.ModerationStatus?>,
          _is.getType<_i567covx.PermissionBasis?>,
          _is.getType<_isaqapjx.Place?>,
          _is.getType<_icvpg946.PlaceCategory?>,
          _is.getType<_ixuwv6na.Story?>,
          _is.getType<_ibohptot.StoryContentType?>,
          _is.getType<_id8jjejv.StorySourceKind?>,
          _is.getType<_id867pwv.StorySubmission?>,
          _is.getType<_ie0avf7g.StoryValidationException?>,
          _is.getType<List<_i84qurp5.Story>>,
          _is.getType<Map<String, String>>,
          _is.getType<List<String>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
        ],
        classNames: const [
          'ModerationStatus',
          'PermissionBasis',
          'Place',
          'PlaceCategory',
          'Story',
          'StoryContentType',
          'StorySourceKind',
          'StorySubmission',
          'StoryValidationException',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'place',
      dartName: 'Place',
      schema: 'public',
      module: 'echoes_of_india',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'title',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'neighborhood',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'city',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'description',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'latitude',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'longitude',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'category',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:PlaceCategory',
          columnDefault: '\'heritage\'',
        ),
        _isp.ColumnDefinition(
          name: 'isCuratedDemo',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'place_latitude_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'latitude',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'place_longitude_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'longitude',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'story',
      dartName: 'Story',
      schema: 'public',
      module: 'echoes_of_india',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'placeId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'title',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'excerpt',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'narrative',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'eraLabel',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'photoStorageKey',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'photoMimeType',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'contentType',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:StoryContentType',
        ),
        _isp.ColumnDefinition(
          name: 'sourceKind',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:StorySourceKind',
        ),
        _isp.ColumnDefinition(
          name: 'sourceTitle',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'sourceUrl',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'sourceAttribution',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'sourceNote',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'contributorName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'permissionBasis',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:PermissionBasis',
          columnDefault: '\'unclear\'',
        ),
        _isp.ColumnDefinition(
          name: 'permissionGranted',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'permissionGrantedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'permissionStatementVersion',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'moderationStatus',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:ModerationStatus',
          columnDefault: '\'pending\'',
        ),
        _isp.ColumnDefinition(
          name: 'submittedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'reviewedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'reviewerNotes',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'submitterUserId',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'isCuratedDemo',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'story_fk_0',
          columns: ['placeId'],
          referenceTable: 'place',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'story_place_status_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'placeId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'moderationStatus',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'story_status_permission_submitted_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'moderationStatus',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'permissionGranted',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'submittedAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _ij1px1jx.ModerationStatus) {
      return _ij1px1jx.ModerationStatus.fromJson(data) as T;
    }
    if (t == _i567covx.PermissionBasis) {
      return _i567covx.PermissionBasis.fromJson(data) as T;
    }
    if (t == _isaqapjx.Place) {
      return _isaqapjx.Place.fromJson(data) as T;
    }
    if (t == _icvpg946.PlaceCategory) {
      return _icvpg946.PlaceCategory.fromJson(data) as T;
    }
    if (t == _ixuwv6na.Story) {
      return _ixuwv6na.Story.fromJson(data) as T;
    }
    if (t == _ibohptot.StoryContentType) {
      return _ibohptot.StoryContentType.fromJson(data) as T;
    }
    if (t == _id8jjejv.StorySourceKind) {
      return _id8jjejv.StorySourceKind.fromJson(data) as T;
    }
    if (t == _id867pwv.StorySubmission) {
      return _id867pwv.StorySubmission.fromJson(data) as T;
    }
    if (t == _ie0avf7g.StoryValidationException) {
      return _ie0avf7g.StoryValidationException.fromJson(data) as T;
    }
    if (t == _is.getType<_ij1px1jx.ModerationStatus?>()) {
      return (data != null ? _ij1px1jx.ModerationStatus.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i567covx.PermissionBasis?>()) {
      return (data != null ? _i567covx.PermissionBasis.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_isaqapjx.Place?>()) {
      return (data != null ? _isaqapjx.Place.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_icvpg946.PlaceCategory?>()) {
      return (data != null ? _icvpg946.PlaceCategory.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ixuwv6na.Story?>()) {
      return (data != null ? _ixuwv6na.Story.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ibohptot.StoryContentType?>()) {
      return (data != null ? _ibohptot.StoryContentType.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_id8jjejv.StorySourceKind?>()) {
      return (data != null ? _id8jjejv.StorySourceKind.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_id867pwv.StorySubmission?>()) {
      return (data != null ? _id867pwv.StorySubmission.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ie0avf7g.StoryValidationException?>()) {
      return (data != null
              ? _ie0avf7g.StoryValidationException.fromJson(data)
              : null)
          as T;
    }
    if (t == List<_i84qurp5.Story>) {
      return (data as List).map((e) => deserialize<_i84qurp5.Story>(e)).toList()
          as T;
    }
    if (t == Map<String, String>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<String>(v)),
          )
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _is.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _ij1px1jx.ModerationStatus => 'ModerationStatus',
      _i567covx.PermissionBasis => 'PermissionBasis',
      _isaqapjx.Place => 'Place',
      _icvpg946.PlaceCategory => 'PlaceCategory',
      _ixuwv6na.Story => 'Story',
      _ibohptot.StoryContentType => 'StoryContentType',
      _id8jjejv.StorySourceKind => 'StorySourceKind',
      _id867pwv.StorySubmission => 'StorySubmission',
      _ie0avf7g.StoryValidationException => 'StoryValidationException',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'echoes_of_india.',
        '',
      );
    }

    switch (data) {
      case _ij1px1jx.ModerationStatus():
        return 'ModerationStatus';
      case _i567covx.PermissionBasis():
        return 'PermissionBasis';
      case _isaqapjx.Place():
        return 'Place';
      case _icvpg946.PlaceCategory():
        return 'PlaceCategory';
      case _ixuwv6na.Story():
        return 'Story';
      case _ibohptot.StoryContentType():
        return 'StoryContentType';
      case _id8jjejv.StorySourceKind():
        return 'StorySourceKind';
      case _id867pwv.StorySubmission():
        return 'StorySubmission';
      case _ie0avf7g.StoryValidationException():
        return 'StoryValidationException';
    }
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'ModerationStatus') {
      return deserialize<_ij1px1jx.ModerationStatus>(data['data']);
    }
    if (dataClassName == 'PermissionBasis') {
      return deserialize<_i567covx.PermissionBasis>(data['data']);
    }
    if (dataClassName == 'Place') {
      return deserialize<_isaqapjx.Place>(data['data']);
    }
    if (dataClassName == 'PlaceCategory') {
      return deserialize<_icvpg946.PlaceCategory>(data['data']);
    }
    if (dataClassName == 'Story') {
      return deserialize<_ixuwv6na.Story>(data['data']);
    }
    if (dataClassName == 'StoryContentType') {
      return deserialize<_ibohptot.StoryContentType>(data['data']);
    }
    if (dataClassName == 'StorySourceKind') {
      return deserialize<_id8jjejv.StorySourceKind>(data['data']);
    }
    if (dataClassName == 'StorySubmission') {
      return deserialize<_id867pwv.StorySubmission>(data['data']);
    }
    if (dataClassName == 'StoryValidationException') {
      return deserialize<_ie0avf7g.StoryValidationException>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('echoes_of_india', this);
    _iacs.Protocol().registerHostProtocol('echoes_of_india', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _isaqapjx.Place:
        return _isaqapjx.Place.t;
      case _ixuwv6na.Story:
        return _ixuwv6na.Story.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

  @override
  String getModuleName() => 'echoes_of_india';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
