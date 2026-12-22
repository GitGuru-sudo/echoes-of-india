import 'dart:convert';
import 'dart:typed_data';

import 'package:echoes_of_india_client/echoes_of_india_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in `main.dart` with the loaded [SharedPreferences] instance.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider is overridden'),
);

final localCacheProvider = Provider<LocalCache>(
  (ref) => LocalCache(ref.watch(sharedPreferencesProvider)),
);

class CachedStories {
  const CachedStories({
    required this.stories,
    required this.photoUrls,
    required this.fetchedAt,
  });

  final List<Story> stories;
  final Map<String, String> photoUrls;
  final DateTime fetchedAt;
}

/// A story that was written on this device but could not reach the server
/// yet. It lives only in local storage until it is delivered.
class OutboxItem {
  const OutboxItem({
    required this.id,
    required this.submission,
    required this.savedAt,
    this.ownerUserId = '',
    this.photoBytes,
    this.photoMimeType,
    this.lastError,
  });

  final String id;
  final StorySubmission submission;

  /// The auth user id of the contributor who wrote this story, captured when
  /// it was queued. A queued story is only ever sent while that same account
  /// is signed in, so a different account on a shared device cannot claim it.
  final String ownerUserId;
  final Uint8List? photoBytes;
  final String? photoMimeType;
  final DateTime savedAt;

  /// Set when the server refused the story (for example, it failed
  /// validation). The item is kept so the contributor can see why, but it is
  /// not retried automatically.
  final String? lastError;

  bool get isBlocked => lastError != null;

  bool belongsTo(String? userId) =>
      userId != null && userId.isNotEmpty && ownerUserId == userId;

  OutboxItem copyWith({String? lastError}) => OutboxItem(
    id: id,
    submission: submission,
    photoBytes: photoBytes,
    photoMimeType: photoMimeType,
    ownerUserId: ownerUserId,
    savedAt: savedAt,
    lastError: lastError ?? this.lastError,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'submission': submission.toJson(),
    'ownerUserId': ownerUserId,
    'photo': photoBytes == null ? null : base64Encode(photoBytes!),
    'photoMimeType': photoMimeType,
    'savedAt': savedAt.toIso8601String(),
    'lastError': lastError,
  };

  static OutboxItem? tryParse(Object? raw) {
    try {
      final map = Map<String, dynamic>.from(raw as Map);
      final photo = map['photo'] as String?;
      return OutboxItem(
        id: map['id'] as String,
        submission: StorySubmission.fromJson(
          Map<String, dynamic>.from(map['submission'] as Map),
        ),
        ownerUserId: map['ownerUserId'] as String? ?? '',
        photoBytes: photo == null ? null : base64Decode(photo),
        photoMimeType: map['photoMimeType'] as String?,
        savedAt: DateTime.parse(map['savedAt'] as String),
        lastError: map['lastError'] as String?,
      );
    } catch (_) {
      return null;
    }
  }
}

/// On-device storage: the last public story catalog (for offline reading),
/// the outbox of undelivered submissions and the contributor's remembered
/// name. It never stores the review-desk passcode or any location history.
class LocalCache {
  LocalCache(this._prefs);

  final SharedPreferences _prefs;

  static const _storiesKey = 'echoes.cache.public_stories.v1';
  static const _photoUrlsKey = 'echoes.cache.photo_urls.v1';
  static const _cachedAtKey = 'echoes.cache.public_stories_at.v1';
  static const _outboxKey = 'echoes.outbox.v1';
  static const _profileKey = 'echoes.profile.v1';
  static const _onboardingKey = 'echoes.onboarding.v1';

  Future<void> savePublicStories(
    List<Story> stories,
    Map<String, String> photoUrls,
  ) async {
    try {
      await _prefs.setString(
        _storiesKey,
        jsonEncode([for (final story in stories) story.toJson()]),
      );
      await _prefs.setString(_photoUrlsKey, jsonEncode(photoUrls));
      await _prefs.setString(
        _cachedAtKey,
        DateTime.now().toUtc().toIso8601String(),
      );
    } catch (_) {
      // A full or unavailable local store must never break live browsing.
    }
  }

  Future<CachedStories?> loadPublicStories() async {
    try {
      final rawStories = _prefs.getString(_storiesKey);
      final rawCachedAt = _prefs.getString(_cachedAtKey);
      if (rawStories == null || rawCachedAt == null) return null;
      final decoded = jsonDecode(rawStories) as List;
      final stories = <Story>[];
      for (final item in decoded) {
        try {
          stories.add(Story.fromJson(Map<String, dynamic>.from(item as Map)));
        } catch (_) {
          // Skip a single corrupt entry instead of losing the whole cache.
        }
      }
      if (stories.isEmpty) return null;
      final photoUrls = <String, String>{};
      final rawUrls = _prefs.getString(_photoUrlsKey);
      if (rawUrls != null) {
        final decodedUrls = jsonDecode(rawUrls);
        if (decodedUrls is Map) {
          for (final entry in decodedUrls.entries) {
            photoUrls[entry.key.toString()] = entry.value.toString();
          }
        }
      }
      return CachedStories(
        stories: stories,
        photoUrls: photoUrls,
        fetchedAt: DateTime.parse(rawCachedAt).toLocal(),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> clearPublicStories() async {
    await _prefs.remove(_storiesKey);
    await _prefs.remove(_photoUrlsKey);
    await _prefs.remove(_cachedAtKey);
  }

  // --- Outbox -------------------------------------------------------------

  Future<List<OutboxItem>> loadOutbox() async {
    final raw = _prefs.getString(_outboxKey);
    if (raw == null) return const [];
    try {
      final decoded = jsonDecode(raw) as List;
      return [
        for (final item in decoded)
          if (OutboxItem.tryParse(item) case final parsed?) parsed,
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveOutbox(List<OutboxItem> items) async {
    if (items.isEmpty) {
      await _prefs.remove(_outboxKey);
      return;
    }
    await _prefs.setString(
      _outboxKey,
      jsonEncode([for (final item in items) item.toJson()]),
    );
  }

  // --- Small profile conveniences ----------------------------------------

  String? get contributorName => _prefs.getString(_profileKey);

  Future<void> saveContributorName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isNotEmpty) await _prefs.setString(_profileKey, trimmed);
  }

  bool get onboardingSeen => _prefs.getBool(_onboardingKey) ?? false;

  Future<void> markOnboardingSeen() => _prefs.setBool(_onboardingKey, true);
}
