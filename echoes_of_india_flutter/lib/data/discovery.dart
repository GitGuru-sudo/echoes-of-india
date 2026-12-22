import 'dart:async';
import 'dart:math' as math;

import 'package:echoes_of_india_client/echoes_of_india_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../core/labels.dart';
import 'providers.dart';

/// Default trigger radius (in metres) for "a story is hidden here".
const double defaultTriggerRadiusMeters = 50;
const double minTriggerRadiusMeters = 10;
const double maxTriggerRadiusMeters = 2000;

/// Where the visitor is (real GPS or simulated walk), how wide the discovery
/// trigger is, and what the walk simulation is doing.
///
/// Only place-level coordinates of published stories are ever compared
/// against this position. The visitor's own coordinates stay on the device
/// and are never sent to the server or stored.
class DiscoveryState {
  const DiscoveryState({
    this.position,
    this.simulated = false,
    this.radiusMeters = defaultTriggerRadiusMeters,
    this.locating = false,
    this.locationUnavailable = false,
    this.walking = false,
    this.notice,
    this.revealedStoryId,
    this.revealSerial = 0,
    this.revealedIds = const <int>{},
    this.walkTargetId,
  });

  final LatLng? position;

  /// True while [position] comes from the on-device walk simulation.
  final bool simulated;

  /// Configurable radius trigger. Starts at 50 metres.
  final double radiusMeters;

  /// True while a real GPS fix is being requested.
  final bool locating;

  /// True when location is denied, switched off or unsupported. The map stays
  /// fully usable in manual mode.
  final bool locationUnavailable;

  /// True while the simulated walk is animating.
  final bool walking;

  /// Friendly explanation for the visitor (location off, nothing to walk to).
  final String? notice;

  /// Story just revealed by a simulated walk, if any.
  final int? revealedStoryId;

  /// Increments each time a story is revealed so the UI can react once per
  /// reveal even if the same story is revealed twice.
  final int revealSerial;

  /// Stories already revealed during this session, so the next walk can move
  /// on to another story.
  final Set<int> revealedIds;

  /// Story the current simulated walk is heading toward.
  final int? walkTargetId;

  bool get hasPosition => position != null;

  DiscoveryState copyWith({
    LatLng? position,
    bool? simulated,
    double? radiusMeters,
    bool? locating,
    bool? locationUnavailable,
    bool? walking,
    String? notice,
    bool clearNotice = false,
    int? revealedStoryId,
    bool clearReveal = false,
    int? revealSerial,
    Set<int>? revealedIds,
    int? walkTargetId,
    bool clearWalkTarget = false,
  }) {
    return DiscoveryState(
      position: position ?? this.position,
      simulated: simulated ?? this.simulated,
      radiusMeters: radiusMeters ?? this.radiusMeters,
      locating: locating ?? this.locating,
      locationUnavailable: locationUnavailable ?? this.locationUnavailable,
      walking: walking ?? this.walking,
      notice: clearNotice ? null : (notice ?? this.notice),
      revealedStoryId: clearReveal
          ? null
          : (revealedStoryId ?? this.revealedStoryId),
      revealSerial: revealSerial ?? this.revealSerial,
      revealedIds: revealedIds ?? this.revealedIds,
      walkTargetId: clearWalkTarget
          ? null
          : (walkTargetId ?? this.walkTargetId),
    );
  }
}

final discoveryProvider = NotifierProvider<DiscoveryNotifier, DiscoveryState>(
  DiscoveryNotifier.new,
);

class DiscoveryNotifier extends Notifier<DiscoveryState> {
  StreamSubscription<Position>? _positionSub;
  int _walkToken = 0;

  @override
  DiscoveryState build() {
    ref.onDispose(() {
      _positionSub?.cancel();
      _walkToken++;
    });
    return const DiscoveryState();
  }

  /// Asks for the device's real position (uses geolocator). If permission is
  /// denied, the service is off, or the platform does not support location,
  /// the app simply switches to manual browsing with an explanatory notice.
  Future<void> startLiveLocation() async {
    if (state.locating) return;
    _walkToken++;
    state = state.copyWith(
      locating: true,
      walking: false,
      simulated: false,
      clearNotice: true,
      clearWalkTarget: true,
    );
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _locationFallback(
          'Location services are switched off. Browse the map and stories '
          'freely, or press Simulate Walk to see a discovery in action.',
        );
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (state.simulated) return;
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _locationFallback(
          'Location permission was not granted. You can still explore the map '
          'and stories by hand, or press Simulate Walk.',
        );
        return;
      }

      final fix = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
      if (state.simulated) return;
      state = state.copyWith(
        locating: false,
        locationUnavailable: false,
        position: LatLng(fix.latitude, fix.longitude),
        simulated: false,
        clearNotice: true,
      );

      await _positionSub?.cancel();
      _positionSub =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 5,
            ),
          ).listen(
            (position) {
              if (state.simulated) return;
              state = state.copyWith(
                position: LatLng(position.latitude, position.longitude),
                locating: false,
                locationUnavailable: false,
              );
            },
            onError: (_) {
              // Keep the last known fix; live updates are best-effort.
            },
          );
    } on TimeoutException {
      _locationFallback(
        'Finding your location took too long. You can browse manually or '
        'press Simulate Walk.',
      );
    } on LocationServiceDisabledException {
      _locationFallback(
        'Location services are switched off. Browse freely or press '
        'Simulate Walk.',
      );
    } on PermissionDeniedException {
      _locationFallback(
        'Location permission was not granted. You can still explore by hand, '
        'or press Simulate Walk.',
      );
    } catch (_) {
      _locationFallback(
        'Live location is not available on this device. The map still works '
        'in manual mode, and Simulate Walk shows discovery in action.',
      );
    }
  }

  void _locationFallback(String notice) {
    if (state.simulated) return;
    state = state.copyWith(
      locating: false,
      locationUnavailable: true,
      notice: notice,
    );
  }

  /// Changes the discovery radius trigger (clamped to a sensible range).
  void setRadius(double meters) {
    final clamped = meters.clamp(
      minTriggerRadiusMeters,
      maxTriggerRadiusMeters,
    );
    state = state.copyWith(radiusMeters: clamped);
  }

  /// Turns off live tracking (the last simulated or real position is kept).
  Future<void> stopLiveTracking() async {
    await _positionSub?.cancel();
    _positionSub = null;
  }

  /// Simulates a walk from a point just outside the trigger radius toward the
  /// next story place. The position moves step by step on the device; once it
  /// enters [DiscoveryState.radiusMeters] of the place, the story is revealed.
  ///
  /// No GPS, network or server write is involved, which makes it reliable for
  /// live demos. The target is the nearest public story not yet revealed in
  /// this session (the cycle starts again once every story has been shown).
  Future<void> simulateWalk(List<Story> stories) async {
    if (state.walking) return;
    final candidates = [
      for (final story in stories)
        if (story.place != null && story.id != null) story,
    ];
    if (candidates.isEmpty) {
      state = state.copyWith(
        notice: 'No published stories are available to walk toward yet.',
      );
      return;
    }

    final origin = state.position ?? const LatLng(28.6129, 77.2295);
    double distanceTo(Story story) => distanceMeters(
      origin.latitude,
      origin.longitude,
      story.place!.latitude,
      story.place!.longitude,
    );

    var revealed = state.revealedIds;
    var pool = [
      for (final story in candidates)
        if (!revealed.contains(story.id)) story,
    ];
    if (pool.isEmpty) {
      revealed = const <int>{};
      pool = candidates;
    }
    pool.sort((a, b) => distanceTo(a).compareTo(distanceTo(b)));
    final target = pool.first;
    final place = target.place!;
    final radius = state.radiusMeters;

    final token = ++_walkToken;
    // Start far enough outside the radius that the visitor sees the trigger
    // happen during the walk, then finish well inside it.
    final startDistance = math.max(160.0, radius * 3.0);
    final endDistance = math.max(6.0, radius * 0.35);
    final bearing = 205.0 + (token % 3) * 40.0;
    final startOffset = offsetLatLng(
      place.latitude,
      place.longitude,
      startDistance,
      bearing,
    );
    final endOffset = offsetLatLng(
      place.latitude,
      place.longitude,
      endDistance,
      bearing,
    );
    final start = LatLng(startOffset.latitude, startOffset.longitude);
    final end = LatLng(endOffset.latitude, endOffset.longitude);

    state = state.copyWith(
      position: start,
      simulated: true,
      walking: true,
      locating: false,
      walkTargetId: target.id,
      revealedIds: revealed,
      clearReveal: true,
      clearNotice: true,
    );

    const steps = 34;
    const stepDelay = Duration(milliseconds: 70);
    var hasRevealed = false;
    for (var step = 1; step <= steps; step++) {
      await Future<void>.delayed(stepDelay);
      if (token != _walkToken) return;
      final t = step / steps;
      final eased = t * t * (3 - 2 * t);
      final latitude = start.latitude + (end.latitude - start.latitude) * eased;
      final longitude =
          start.longitude + (end.longitude - start.longitude) * eased;
      final remaining = distanceMeters(
        latitude,
        longitude,
        place.latitude,
        place.longitude,
      );
      final point = LatLng(latitude, longitude);
      if (!hasRevealed && remaining <= radius) {
        hasRevealed = true;
        state = state.copyWith(
          position: point,
          revealedStoryId: target.id,
          revealSerial: state.revealSerial + 1,
          revealedIds: {...state.revealedIds, target.id!},
        );
      } else {
        state = state.copyWith(position: point);
      }
    }
    if (token != _walkToken) return;
    state = state.copyWith(walking: false);
  }

  /// Aborts an in-progress simulated walk immediately.
  void stopWalk() {
    if (!state.walking) return;
    _walkToken++;
    state = state.copyWith(walking: false);
  }

  void clearReveal() {
    state = state.copyWith(clearReveal: true);
  }

  void dismissNotice() {
    state = state.copyWith(clearNotice: true);
  }
}

/// A public story paired with its distance from the current position.
class NearbyStory {
  const NearbyStory({
    required this.story,
    required this.distanceMeters,
    required this.withinRadius,
  });

  final Story story;
  final double distanceMeters;
  final bool withinRadius;
}

/// Public stories ordered by distance from the current real or simulated
/// position (closest first). When there is no position yet, the server order
/// (newest first) is kept.
final rankedStoriesProvider = Provider<List<NearbyStory>>((ref) {
  final stories =
      ref.watch(publicStoriesProvider).valueOrNull?.stories ?? const <Story>[];
  final discovery = ref.watch(discoveryProvider);
  final position = discovery.position;
  final ranked = <NearbyStory>[];
  for (final story in stories) {
    final place = story.place;
    if (place == null) continue;
    final distance = position == null
        ? double.infinity
        : distanceMeters(
            position.latitude,
            position.longitude,
            place.latitude,
            place.longitude,
          );
    ranked.add(
      NearbyStory(
        story: story,
        distanceMeters: distance,
        withinRadius: position != null && distance <= discovery.radiusMeters,
      ),
    );
  }
  if (position != null) {
    ranked.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
  }
  return ranked;
});

/// Stories that are currently inside the trigger radius, closest first.
final storiesWithinRadiusProvider = Provider<List<NearbyStory>>((ref) {
  return [
    for (final item in ref.watch(rankedStoriesProvider))
      if (item.withinRadius) item,
  ];
});

/// The story a simulated walk just revealed, looked up in the public catalog.
final revealedStoryProvider = Provider<Story?>((ref) {
  final id = ref.watch(discoveryProvider).revealedStoryId;
  if (id == null) return null;
  final stories =
      ref.watch(publicStoriesProvider).valueOrNull?.stories ?? const <Story>[];
  for (final story in stories) {
    if (story.id == id) return story;
  }
  return null;
});
