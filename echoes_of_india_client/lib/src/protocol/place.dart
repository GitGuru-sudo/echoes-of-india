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
import 'place_category.dart' as _icvpg946;

abstract class Place
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Place._({
    this.id,
    required this.title,
    this.neighborhood,
    required this.city,
    required this.description,
    required this.latitude,
    required this.longitude,
    _icvpg946.PlaceCategory? category,
    bool? isCuratedDemo,
    required this.createdAt,
  }) : category = category ?? _icvpg946.PlaceCategory.heritage,
       isCuratedDemo = isCuratedDemo ?? false;

  factory Place({
    int? id,
    required String title,
    String? neighborhood,
    required String city,
    required String description,
    required double latitude,
    required double longitude,
    _icvpg946.PlaceCategory? category,
    bool? isCuratedDemo,
    required DateTime createdAt,
  }) = _PlaceImpl;

  factory Place.fromJson(Map<String, dynamic> jsonSerialization) {
    return Place(
      id: jsonSerialization['id'] as int?,
      title: jsonSerialization['title'] as String,
      neighborhood: jsonSerialization['neighborhood'] as String?,
      city: jsonSerialization['city'] as String,
      description: jsonSerialization['description'] as String,
      latitude: (jsonSerialization['latitude'] as num).toDouble(),
      longitude: (jsonSerialization['longitude'] as num).toDouble(),
      category: jsonSerialization['category'] == null
          ? null
          : _icvpg946.PlaceCategory.fromJson(
              (jsonSerialization['category'] as String),
            ),
      isCuratedDemo: jsonSerialization['isCuratedDemo'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isCuratedDemo']),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String title;

  String? neighborhood;

  String city;

  String description;

  double latitude;

  double longitude;

  _icvpg946.PlaceCategory category;

  bool isCuratedDemo;

  DateTime createdAt;

  /// Returns a shallow copy of this [Place]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Place copyWith({
    int? id,
    String? title,
    String? neighborhood,
    String? city,
    String? description,
    double? latitude,
    double? longitude,
    _icvpg946.PlaceCategory? category,
    bool? isCuratedDemo,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Place',
      if (id != null) 'id': id,
      'title': title,
      if (neighborhood != null) 'neighborhood': neighborhood,
      'city': city,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'category': category.toJson(),
      'isCuratedDemo': isCuratedDemo,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Place',
      if (id != null) 'id': id,
      'title': title,
      if (neighborhood != null) 'neighborhood': neighborhood,
      'city': city,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'category': category.toJson(),
      'isCuratedDemo': isCuratedDemo,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PlaceImpl extends Place {
  _PlaceImpl({
    int? id,
    required String title,
    String? neighborhood,
    required String city,
    required String description,
    required double latitude,
    required double longitude,
    _icvpg946.PlaceCategory? category,
    bool? isCuratedDemo,
    required DateTime createdAt,
  }) : super._(
         id: id,
         title: title,
         neighborhood: neighborhood,
         city: city,
         description: description,
         latitude: latitude,
         longitude: longitude,
         category: category,
         isCuratedDemo: isCuratedDemo,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Place]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Place copyWith({
    Object? id = _Undefined,
    String? title,
    Object? neighborhood = _Undefined,
    String? city,
    String? description,
    double? latitude,
    double? longitude,
    _icvpg946.PlaceCategory? category,
    bool? isCuratedDemo,
    DateTime? createdAt,
  }) {
    return Place(
      id: id is int? ? id : this.id,
      title: title ?? this.title,
      neighborhood: neighborhood is String? ? neighborhood : this.neighborhood,
      city: city ?? this.city,
      description: description ?? this.description,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      category: category ?? this.category,
      isCuratedDemo: isCuratedDemo ?? this.isCuratedDemo,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
