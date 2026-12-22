import 'dart:async';
import 'dart:typed_data';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:echoes_of_india_client/echoes_of_india_client.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../client.dart';
import '../core/labels.dart';
import 'local_cache.dart';

/// The generated Serverpod client. Overridable in tests.
final clientProvider = Provider<Client>((ref) => client);

/// Which shell destination is showing (Discover, Share, Review desk, You).
final homeTabProvider = StateProvider<int>((ref) => 0);

/// Device connectivity updates. Used to retry queued submissions and refresh
/// the catalog when a connection returns. The list is non-empty in
/// `connectivity_plus` 6.x; an entry of [ConnectivityResult.none] means offline.
final connectivityProvider = StreamProvider<List<ConnectivityResult>>((ref) {
  return Connectivity().onConnectivityChanged;
});

/// True while the device reports some usable network interface. Treats unknown
/// (stream not yet delivered) as online so the UI never starts in offline mode.
final isOnlineProvider = Provider<bool>((ref) {
  final results = ref.watch(connectivityProvider).valueOrNull;
  if (results == null) return true;
  return results.any((result) => result != ConnectivityResult.none);
});

/// How long a plain read may take before we treat the server as unreachable.
const _readTimeout = Duration(seconds: 20);

/// Photo uploads carry up to 5 MB of image data, so they get a longer budget.
const _uploadTimeout = Duration(seconds: 45);

/// Every server call the app makes goes through this repository. It adds
/// timeouts, keeps resolved photo URLs in memory and gives the UI one place to
/// talk to the generated client.
class StoryRepository {
  StoryRepository(this._client, this._cache);

  final Client _client;
  final LocalCache _cache;
  final Map<String, String> _photoUrlCache = {};

  bool get isSignedIn => _client.auth.isAuthenticated;

  // --- Public catalog -----------------------------------------------------

  Future<List<Story>> fetchPublicStories() async {
    return _client.story.listPublicStories().timeout(_readTimeout);
  }

  Future<List<Story>> fetchMySubmissions() async {
    return _client.contribution.mySubmissions().timeout(_readTimeout);
  }

  // --- Photos -------------------------------------------------------------

  /// Resolves storage keys to public download URLs. Unknown keys are simply
  /// left out, and a network failure never prevents stories from rendering.
  Future<Map<String, String>> resolvePhotoUrls(Iterable<String> keys) async {
    final wanted = keys.where((key) => key.isNotEmpty).toSet();
    final missing = [
      for (final key in wanted)
        if (!_photoUrlCache.containsKey(key)) key,
    ];
    if (missing.isNotEmpty) {
      try {
        final resolved = await _client.story
            .photoUrls(missing)
            .timeout(_readTimeout);
        for (final entry in resolved.entries) {
          if (entry.value.isNotEmpty) {
            _photoUrlCache[entry.key] = entry.value;
          }
        }
      } catch (_) {
        // Photos are optional: keep placeholders and try again next time.
      }
    }
    return {
      for (final key in wanted)
        if (_photoUrlCache[key] case final url?) key: url,
    };
  }

  Future<String?> photoUrlFor(String key) async {
    if (key.isEmpty) return null;
    final cached = _photoUrlCache[key];
    if (cached != null) return cached;
    final resolved = await resolvePhotoUrls([key]);
    return resolved[key];
  }

  /// Reuses URLs that were saved together with the offline story cache.
  void seedPhotoUrls(Map<String, String> urls) {
    _photoUrlCache.addAll(urls);
  }

  // --- Contribution -------------------------------------------------------

  Future<Story> submitStory(
    StorySubmission submission, {
    Uint8List? photoBytes,
    String? photoMimeType,
  }) async {
    return _client.contribution
        .submitStory(
          submission,
          photoBytes: photoBytes == null
              ? null
              : ByteData.sublistView(photoBytes),
          photoMimeType: photoBytes == null ? null : photoMimeType,
        )
        .timeout(_uploadTimeout);
  }

  // --- Moderation ---------------------------------------------------------

  /// Verifies the passcode by fetching the pending queue. Throws
  /// [StoryValidationException] when the passcode is wrong.
  Future<List<Story>> fetchModerationQueue(
    String passcode, {
    ModerationStatus? status,
  }) async {
    return _client.moderation
        .listQueue(passcode, status: status ?? ModerationStatus.pending)
        .timeout(_readTimeout);
  }

  Future<Story> approveStory(
    String passcode,
    int storyId, {
    String? note,
  }) async {
    return _client.moderation
        .approveStory(passcode, storyId, note: note)
        .timeout(_readTimeout);
  }

  Future<Story> rejectStory(
    String passcode,
    int storyId, {
    String? note,
  }) async {
    return _client.moderation
        .rejectStory(passcode, storyId, note: note)
        .timeout(_readTimeout);
  }

  // Kept so callers can be explicit about persistence when needed.
  LocalCache get cache => _cache;
}

final storyRepositoryProvider = Provider<StoryRepository>(
  (ref) => StoryRepository(
    ref.watch(clientProvider),
    ref.watch(localCacheProvider),
  ),
);

// ---------------------------------------------------------------------------
// Auth
// ---------------------------------------------------------------------------

/// Notifies listeners whenever the Serverpod auth session changes.
class AuthStateNotifier extends ChangeNotifier {
  AuthStateNotifier(this._client) {
    _client.auth.authInfoListenable.addListener(_onAuthChanged);
  }

  final Client _client;

  void _onAuthChanged() => notifyListeners();

  bool get isSignedIn => _client.auth.isAuthenticated;

  Future<void> signOut() => _client.auth.signOutDevice();

  @override
  void dispose() {
    _client.auth.authInfoListenable.removeListener(_onAuthChanged);
    super.dispose();
  }
}

final authProvider = ChangeNotifierProvider<AuthStateNotifier>(
  (ref) => AuthStateNotifier(ref.watch(clientProvider)),
);

// ---------------------------------------------------------------------------
// Public stories (with offline cache fallback)
// ---------------------------------------------------------------------------

class PublicStoriesState {
  const PublicStoriesState({
    required this.stories,
    required this.photoUrls,
    this.fetchedAt,
    this.fromCache = false,
    this.cacheReason,
  });

  final List<Story> stories;
  final Map<String, String> photoUrls;
  final DateTime? fetchedAt;

  /// True when the live server could not be reached and the saved catalog is
  /// being shown instead.
  final bool fromCache;

  /// Why the live catalog could not be loaded, when [fromCache] is true.
  final String? cacheReason;

  Map<int, Story> get byId => {
    for (final story in stories)
      if (story.id != null) story.id!: story,
  };
}

final publicStoriesProvider =
    AsyncNotifierProvider<PublicStoriesNotifier, PublicStoriesState>(
      PublicStoriesNotifier.new,
    );

class PublicStoriesNotifier extends AsyncNotifier<PublicStoriesState> {
  @override
  Future<PublicStoriesState> build() => _load();

  Future<PublicStoriesState> _load() async {
    final repo = ref.watch(storyRepositoryProvider);
    final cache = ref.read(localCacheProvider);
    try {
      final stories = await repo.fetchPublicStories();
      final photoKeys = [
        for (final story in stories)
          if (story.photoStorageKey case final key?) key,
      ];
      final photoUrls = await repo.resolvePhotoUrls(photoKeys);
      unawaited(cache.savePublicStories(stories, photoUrls));
      return PublicStoriesState(
        stories: stories,
        photoUrls: photoUrls,
        fetchedAt: DateTime.now(),
      );
    } catch (error) {
      // Fall back to the saved catalog only when the failure is about
      // reaching the server. A validation or auth error is a real error.
      if (_isReachabilityFailure(error)) {
        final cached = await cache.loadPublicStories();
        if (cached != null) {
          repo.seedPhotoUrls(cached.photoUrls);
          return PublicStoriesState(
            stories: cached.stories,
            photoUrls: cached.photoUrls,
            fetchedAt: cached.fetchedAt,
            fromCache: true,
            cacheReason: friendlyCacheReason(error),
          );
        }
      }
      rethrow;
    }
  }

  /// Re-fetches the public catalog. If the refresh fails while an earlier
  /// catalog is on screen, that earlier catalog is kept and the error is
  /// rethrown so the UI can mention it without blanking the map.
  Future<void> refresh() async {
    final previous = state.valueOrNull;
    final result = await AsyncValue.guard(_load);
    if (result.hasError) {
      if (previous != null) throw result.error!;
      state = result;
      return;
    }
    state = result;
  }
}

bool _isReachabilityFailure(Object error) {
  if (isNetworkFailure(error)) return true;
  if (error is ServerpodClientNetworkException) return true;
  if (error is TimeoutException) return true;
  if (error is ServerpodClientHttpException) {
    return error.statusCode >= 500 ||
        error.statusCode == 408 ||
        error.statusCode == 429;
  }
  return false;
}

String friendlyCacheReason(Object error) {
  if (error is TimeoutException) return 'The server took too long to respond.';
  if (error is ServerpodClientNetworkException) {
    return 'The server could not be reached.';
  }
  if (error is ServerpodClientHttpException) {
    return 'The server replied with an error (${error.statusCode}).';
  }
  return 'The server could not be reached.';
}

/// Resolves the public URL of one stored photo. Returns `null` when the story
/// has no photo, or when the photo cannot be found.
final photoUrlProvider = FutureProvider.family<String?, String>(
  (ref, storageKey) =>
      ref.watch(storyRepositoryProvider).photoUrlFor(storageKey),
);
