import 'dart:async';

import 'package:echoes_of_india_client/echoes_of_india_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/labels.dart';
import '../core/theme.dart';
import '../data/discovery.dart';
import '../data/providers.dart';
import '../widgets/common.dart';
import '../widgets/story_card.dart';
import 'story_detail_screen.dart';

const _osmLibertyUrl = 'https://www.openstreetmap.org/copyright';
const _initialCenter = LatLng(28.6129, 77.2295);
const _radiusChoices = <double>[50, 100, 250, 500, 1000];
const _mobileSheetHeight = 232.0;

/// Feature 1 — location-based map discovery.
///
/// Map-first on mobile with a compact story carousel and a map/list switch;
/// on desktop the story list and the map sit side by side. Works with real
/// GPS when permission is granted, falls back to manual browsing when it is
/// not, and always offers Simulate Walk for a reliable demonstration.
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  bool _mapReady = false;
  bool _listMode = false;
  bool _fittedToStories = false;
  bool _requestedLocation = false;
  StoryContentType? _typeFilter;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      final next = _searchController.text;
      if (next != _query) setState(() => _query = next);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _requestedLocation) return;
      _requestedLocation = true;
      // Ask for a real fix once. If permission is denied or unavailable the
      // notifier switches to manual mode with a friendly notice.
      unawaited(ref.read(discoveryProvider.notifier).startLiveLocation());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  // --- Camera helpers -----------------------------------------------------

  void _fitToStories(List<Story> stories) {
    if (!_mapReady || _fittedToStories) return;
    final points = <LatLng>[
      for (final story in stories)
        if (story.place != null)
          LatLng(story.place!.latitude, story.place!.longitude),
    ];
    if (points.isEmpty) return;
    _fittedToStories = true;
    if (points.length == 1) {
      _mapController.move(points.first, 14.5);
      return;
    }
    _mapController.fitCamera(
      CameraFit.coordinates(
        coordinates: points,
        padding: const EdgeInsets.all(64),
        maxZoom: 13.8,
        minZoom: 9.5,
      ),
    );
  }

  void _moveToPlace(Story story) {
    final place = story.place;
    if (!_mapReady || place == null) return;
    final zoom = _mapController.camera.zoom < 14.5
        ? 14.5
        : _mapController.camera.zoom;
    _mapController.move(LatLng(place.latitude, place.longitude), zoom);
  }

  // --- Actions ------------------------------------------------------------

  Future<void> _refreshStories() async {
    try {
      await ref.read(publicStoriesProvider.notifier).refresh();
    } catch (error) {
      if (!mounted) return;
      _snack(friendlyError(error));
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _startWalk() async {
    final stories =
        ref.read(publicStoriesProvider).valueOrNull?.stories ?? const <Story>[];
    if (stories.isEmpty) {
      _snack(
        'No published stories are available to walk toward yet. '
        'Pull to refresh in a moment.',
      );
      return;
    }
    if (_listMode) {
      setState(() => _listMode = false);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(ref.read(discoveryProvider.notifier).simulateWalk(stories));
        }
      });
      return;
    }
    unawaited(ref.read(discoveryProvider.notifier).simulateWalk(stories));
  }

  Future<void> _locateMe() async {
    final before = ref.read(discoveryProvider).position;
    await ref.read(discoveryProvider.notifier).startLiveLocation();
    if (!mounted) return;
    final discovery = ref.read(discoveryProvider);
    if (discovery.position != null &&
        !discovery.simulated &&
        discovery.position != before) {
      _mapController.move(discovery.position!, 14.8);
    }
  }

  void _openStory(Story story) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StoryDetailScreen(story: story),
      ),
    );
  }

  Future<void> _showRevealSheet(Story story) async {
    final photoUrl = ref
        .read(publicStoriesProvider)
        .valueOrNull
        ?.photoUrls[story.photoStorageKey];
    final radius = ref.read(discoveryProvider).radiusMeters;
    final open = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _RevealSheet(
        story: story,
        photoUrl: photoUrl,
        radiusMeters: radius,
      ),
    );
    if (open == true && mounted) _openStory(story);
  }

  Future<void> _showPreviewSheet(NearbyStory item) async {
    final photoUrl = ref
        .read(publicStoriesProvider)
        .valueOrNull
        ?.photoUrls[item.story.photoStorageKey];
    final open = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PreviewSheet(item: item, photoUrl: photoUrl),
    );
    if (open == true && mounted) _openStory(item.story);
  }

  // --- Build --------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    ref.listen<DiscoveryState>(discoveryProvider, _onDiscoveryChanged);
    ref.listen<AsyncValue<PublicStoriesState>>(publicStoriesProvider, (
      previous,
      next,
    ) {
      final stories = next.valueOrNull?.stories;
      if (stories != null && stories.isNotEmpty && !_fittedToStories) {
        final discovery = ref.read(discoveryProvider);
        // Only auto-fit when the visitor is not already standing among the
        // stories; a real GPS fix near a story takes priority.
        if (discovery.position == null) _fitToStories(stories);
      }
    });

    final state = ref.watch(publicStoriesProvider);
    final discovery = ref.watch(discoveryProvider);
    final ranked = ref.watch(rankedStoriesProvider);
    final value = state.valueOrNull;
    final photoUrls = value?.photoUrls ?? const <String, String>{};
    final visible = _filter(ranked);
    final isWide = MediaQuery.sizeOf(context).width >= 1000;

    final offlineBanner = value?.fromCache == true
        ? OfflineBanner(
            message:
                'Showing stories saved on this device. ${value?.cacheReason ?? 'The server could not be reached.'}',
            onRetry: _refreshStories,
          )
        : null;

    if (isWide) {
      return Row(
        children: [
          SizedBox(
            width: 412,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: EchoColors.ivory,
                border: Border(right: BorderSide(color: EchoColors.line)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (offlineBanner != null) offlineBanner,
                  EchoPageHeader(
                    title: 'Discover',
                    subtitle:
                        'Stories hidden in the place you stand. Browse freely, or let the map guide you.',
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 12),
                    trailing: IconButton(
                      tooltip: 'Refresh stories',
                      onPressed: _refreshStories,
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 4, 22, 10),
                    child: _SearchField(
                      controller: _searchController,
                      onClear: () => _searchController.clear(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 10),
                    child: Row(
                      children: [
                        _RadiusPicker(
                          radius: discovery.radiusMeters,
                          onChanged: (value) => ref
                              .read(discoveryProvider.notifier)
                              .setRadius(value),
                        ),
                        const Spacer(),
                        Text(
                          '${visible.length} ${visible.length == 1 ? 'story' : 'stories'}',
                          style: EchoTheme.sans(
                            12.5,
                            FontWeight.w500,
                            color: EchoColors.stoneDeep,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _TypeFilterBar(
                    selected: _typeFilter,
                    onChanged: (value) => setState(() => _typeFilter = value),
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
                  ),
                  if (discovery.notice != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 2, 22, 8),
                      child: _NoticeBanner(
                        text: discovery.notice!,
                        onClose: () => ref
                            .read(discoveryProvider.notifier)
                            .dismissNotice(),
                      ),
                    ),
                  Expanded(
                    child: _StoryListBody(
                      state: state,
                      visible: visible,
                      photoUrls: photoUrls,
                      onRetry: _refreshStories,
                      onTap: _openStory,
                      padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: _buildMapArea(discovery, visible)),
        ],
      );
    }

    return Column(
      children: [
        if (offlineBanner != null) offlineBanner,
        Expanded(
          child: _listMode
              ? _buildMobileList(discovery, state, visible, photoUrls)
              : _buildMobileMap(discovery, state, visible, photoUrls),
        ),
      ],
    );
  }

  void _onDiscoveryChanged(DiscoveryState? previous, DiscoveryState next) {
    final wasWalking = previous?.walking ?? false;
    if (_mapReady && !_listMode && next.position != null) {
      if (next.walking) {
        // Follow the walker smoothly on the map.
        _mapController.move(next.position!, 15.6);
      } else if (!next.simulated && previous?.simulated == true) {
        _mapController.move(next.position!, 14.8);
      }
    }

    // A real fix arrived: move the map to the visitor if they are reasonably
    // close to published stories, otherwise keep the heritage map in view.
    final gotRealFix =
        !next.simulated &&
        next.position != null &&
        (previous == null ||
            previous.position == null ||
            previous.simulated ||
            previous.locating);
    if (gotRealFix) {
      final ranked = ref.read(rankedStoriesProvider);
      final nearest = ranked.isEmpty ? null : ranked.first;
      if (nearest == null || nearest.distanceMeters <= 30000) {
        if (_mapReady && !_listMode) {
          _mapController.move(next.position!, 14.8);
        }
        _fittedToStories = true;
      } else {
        _fittedToStories = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _snack(
            'You are ${formatDistance(nearest.distanceMeters)} from the nearest '
            'published story. Showing the heritage map — press Simulate Walk '
            'to step into a story wherever you are.',
          );
        });
      }
    }

    // A story was just revealed by the simulated walk.
    if (next.revealSerial > (previous?.revealSerial ?? 0) &&
        next.revealedStoryId != null) {
      final stories =
          ref.read(publicStoriesProvider).valueOrNull?.stories ??
          const <Story>[];
      Story? revealed;
      for (final story in stories) {
        if (story.id == next.revealedStoryId) {
          revealed = story;
          break;
        }
      }
      final story = revealed;
      if (story != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) unawaited(_showRevealSheet(story));
        });
      }
    }

    if (wasWalking && !next.walking && next.notice != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _snack(next.notice!);
      });
    }
  }

  List<NearbyStory> _filter(List<NearbyStory> ranked) {
    final query = _query.trim().toLowerCase();
    return [
      for (final item in ranked)
        if ((_typeFilter == null || item.story.contentType == _typeFilter) &&
            (query.isEmpty || _matches(item.story, query)))
          item,
    ];
  }

  bool _matches(Story story, String query) {
    final place = story.place;
    final haystack = <String>[
      story.title,
      story.excerpt,
      story.narrative,
      story.eraLabel ?? '',
      story.contributorName,
      place?.title ?? '',
      place?.neighborhood ?? '',
      place?.city ?? '',
      contentTypeLabel(story.contentType),
      sourceKindLabel(story.sourceKind),
    ].join(' ').toLowerCase();
    return haystack.contains(query);
  }

  // --- Map ----------------------------------------------------------------

  Widget _buildMapArea(DiscoveryState discovery, List<NearbyStory> visible) {
    final state = ref.watch(publicStoriesProvider);
    final photoUrls = state.valueOrNull?.photoUrls ?? const <String, String>{};
    final allRanked = ref.watch(rankedStoriesProvider);
    return Stack(
      children: [
        Positioned.fill(child: _buildMap(discovery, visible)),
        // Top-left: live status / walk indicator.
        Positioned(
          left: 16,
          top: 16,
          child: SafeArea(child: _buildMapStatusChip(discovery, allRanked)),
        ),
        // Right controls.
        Positioned(
          right: 16,
          top: 16,
          child: SafeArea(
            child: Column(
              children: [
                _RoundMapButton(
                  icon: discovery.locating
                      ? Icons.my_location_rounded
                      : Icons.gps_fixed_rounded,
                  tooltip: 'Use my location',
                  busy: discovery.locating,
                  onTap: _locateMe,
                ),
                const SizedBox(height: 8),
                _RoundMapButton(
                  icon: Icons.refresh_rounded,
                  tooltip: 'Refresh stories',
                  onTap: _refreshStories,
                ),
              ],
            ),
          ),
        ),
        // Bottom-left attribution (kept clear of the sheet).
        Positioned(left: 16, bottom: 16, child: const _MapAttribution()),
        // Simulate Walk primary action.
        Positioned(
          left: 0,
          right: 0,
          bottom: 22,
          child: Center(
            child: _SimulateWalkButton(
              walking: discovery.walking,
              targetTitle: _walkTargetTitle(discovery, allRanked),
              onPressed: discovery.walking
                  ? () => ref.read(discoveryProvider.notifier).stopWalk()
                  : _startWalk,
            ),
          ),
        ),
        // Empty/error hint when the catalog failed and nothing is cached.
        if (state.hasError && state.valueOrNull == null)
          Positioned(
            left: 16,
            right: 16,
            top: 80,
            child: _FloatingMessage(
              message: friendlyError(state.error!),
              actionLabel: 'Try again',
              onAction: _refreshStories,
            ),
          ),
        if (photoUrls.isEmpty && state.valueOrNull?.stories.isNotEmpty == true)
          const SizedBox.shrink(),
      ],
    );
  }

  String? _walkTargetTitle(DiscoveryState discovery, List<NearbyStory> ranked) {
    final id = discovery.walkTargetId;
    if (id == null) return null;
    for (final item in ranked) {
      if (item.story.id == id)
        return item.story.place?.title ?? item.story.title;
    }
    return null;
  }

  Widget _buildMapStatusChip(
    DiscoveryState discovery,
    List<NearbyStory> ranked,
  ) {
    if (discovery.walking) {
      final target = _walkTargetTitle(discovery, ranked);
      return _MapStatusChip(
        icon: Icons.directions_walk_rounded,
        label: target == null ? 'Walking…' : 'Walking toward $target',
        highlight: true,
      );
    }
    if (discovery.position == null) {
      return const _MapStatusChip(
        icon: Icons.explore_outlined,
        label: 'Manual browsing',
      );
    }
    final within = ranked.where((item) => item.withinRadius).length;
    return _MapStatusChip(
      icon: discovery.simulated
          ? Icons.directions_walk_rounded
          : Icons.my_location_rounded,
      label: discovery.simulated
          ? 'Simulated position · ${formatRadius(discovery.radiusMeters)} radius'
          : within > 0
          ? '$within ${within == 1 ? 'story' : 'stories'} within ${formatRadius(discovery.radiusMeters)}'
          : 'Inside ${formatRadius(discovery.radiusMeters)} radius: no stories',
      highlight: within > 0,
    );
  }

  Widget _buildMap(DiscoveryState discovery, List<NearbyStory> visible) {
    final position = discovery.position;
    final targetId = discovery.walkTargetId;
    LatLng? targetPoint;
    if (discovery.walking && targetId != null) {
      for (final item in visible) {
        if (item.story.id == targetId && item.story.place != null) {
          targetPoint = LatLng(
            item.story.place!.latitude,
            item.story.place!.longitude,
          );
          break;
        }
      }
    }

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: _initialCenter,
        initialZoom: 12.2,
        minZoom: 3,
        maxZoom: 18,
        backgroundColor: EchoColors.paper,
        onMapReady: () {
          _mapReady = true;
          final stories =
              ref.read(publicStoriesProvider).valueOrNull?.stories ??
              const <Story>[];
          if (stories.isNotEmpty && !_fittedToStories) {
            _fitToStories(stories);
          }
          final current = ref.read(discoveryProvider);
          if (current.position != null && current.simulated) {
            _mapController.move(
              current.position!,
              current.walking ? 15.6 : 14.8,
            );
          }
        },
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'in.echoesofindia.app',
          maxNativeZoom: 19,
        ),
        if (position != null)
          CircleLayer(
            circles: [
              CircleMarker(
                point: position,
                radius: discovery.radiusMeters,
                useRadiusInMeter: true,
                color: EchoColors.gold.withValues(alpha: 0.13),
                borderColor: EchoColors.gold.withValues(alpha: 0.85),
                borderStrokeWidth: 1.6,
              ),
            ],
          ),
        if (discovery.walking && position != null && targetPoint != null)
          PolylineLayer(
            polylines: [
              Polyline(
                points: [position, targetPoint],
                strokeWidth: 3,
                color: EchoColors.gold.withValues(alpha: 0.75),
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            for (final item in visible)
              if (item.story.place != null && item.story.id != null)
                Marker(
                  point: LatLng(
                    item.story.place!.latitude,
                    item.story.place!.longitude,
                  ),
                  width: 46,
                  height: 54,
                  alignment: Alignment.topCenter,
                  child: _StoryPin(
                    story: item.story,
                    withinRadius: item.withinRadius,
                    onTap: () {
                      _moveToPlace(item.story);
                      unawaited(_showPreviewSheet(item));
                    },
                  ),
                ),
          ],
        ),
        if (position != null)
          MarkerLayer(
            markers: [
              Marker(
                point: position,
                width: 26,
                height: 26,
                child: _VisitorDot(simulated: discovery.simulated),
              ),
            ],
          ),
      ],
    );
  }

  // --- Mobile -------------------------------------------------------------

  Widget _buildMobileMap(
    DiscoveryState discovery,
    AsyncValue<PublicStoriesState> state,
    List<NearbyStory> visible,
    Map<String, String> photoUrls,
  ) {
    final hasPosition = discovery.position != null;
    final stories = state.valueOrNull?.stories ?? const <Story>[];
    return Stack(
      children: [
        Positioned.fill(child: _buildMap(discovery, visible)),
        // Header + notice overlay.
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
                        decoration: BoxDecoration(
                          color: EchoColors.charcoal.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: EchoColors.gold.withValues(alpha: 0.45),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: EchoColors.ink.withValues(alpha: 0.22),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: const EchoWordmark(compact: true),
                      ),
                      const Spacer(),
                      _RadiusPicker(
                        radius: discovery.radiusMeters,
                        compact: true,
                        onChanged: (value) => ref
                            .read(discoveryProvider.notifier)
                            .setRadius(value),
                      ),
                      const SizedBox(width: 6),
                      _RoundMapButton(
                        icon: _listMode
                            ? Icons.map_outlined
                            : Icons.view_list_rounded,
                        tooltip: _listMode ? 'Map view' : 'Story list',
                        onTap: () => setState(() => _listMode = !_listMode),
                      ),
                    ],
                  ),
                  if (discovery.notice != null) ...[
                    const SizedBox(height: 8),
                    _NoticeBanner(
                      text: discovery.notice!,
                      onClose: () =>
                          ref.read(discoveryProvider.notifier).dismissNotice(),
                    ),
                  ],
                  if (discovery.walking) ...[
                    const SizedBox(height: 8),
                    _MapStatusChip(
                      icon: Icons.directions_walk_rounded,
                      label: _walkTargetTitle(discovery, visible) == null
                          ? 'Walking…'
                          : 'Walking toward ${_walkTargetTitle(discovery, visible)}',
                      highlight: true,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        // Floating map controls.
        Positioned(
          right: 12,
          bottom: _mobileSheetHeight + 72,
          child: Column(
            children: [
              _RoundMapButton(
                icon: Icons.gps_fixed_rounded,
                tooltip: 'Use my location',
                busy: discovery.locating,
                onTap: _locateMe,
              ),
              const SizedBox(height: 8),
              _RoundMapButton(
                icon: Icons.refresh_rounded,
                tooltip: 'Refresh stories',
                onTap: _refreshStories,
              ),
            ],
          ),
        ),
        // Simulate Walk button.
        Positioned(
          left: 0,
          right: 0,
          bottom: _mobileSheetHeight + 14,
          child: Center(
            child: _SimulateWalkButton(
              walking: discovery.walking,
              targetTitle: _walkTargetTitle(discovery, visible),
              onPressed: discovery.walking
                  ? () => ref.read(discoveryProvider.notifier).stopWalk()
                  : _startWalk,
            ),
          ),
        ),
        // Bottom sheet with nearby stories.
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _MobileStorySheet(
            height: _mobileSheetHeight,
            state: state,
            visible: visible,
            photoUrls: photoUrls,
            hasPosition: hasPosition,
            radius: discovery.radiusMeters,
            totalCount: stories.length,
            onRetry: _refreshStories,
            onTap: _openStory,
            onShowList: () => setState(() => _listMode = true),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileList(
    DiscoveryState discovery,
    AsyncValue<PublicStoriesState> state,
    List<NearbyStory> visible,
    Map<String, String> photoUrls,
  ) {
    final value = state.valueOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EchoPageHeader(
                title: 'Discover',
                subtitle: 'Browse every published story, nearest first.',
                padding: const EdgeInsets.fromLTRB(20, 12, 14, 10),
                trailing: IconButton.filledTonal(
                  tooltip: 'Map view',
                  onPressed: () => setState(() => _listMode = false),
                  icon: const Icon(Icons.map_outlined),
                ),
              ),
              if (value?.fromCache == true)
                OfflineBanner(
                  message:
                      'Showing stories saved on this device. ${value?.cacheReason ?? 'The server could not be reached.'}',
                  onRetry: _refreshStories,
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                child: _SearchField(
                  controller: _searchController,
                  onClear: () => _searchController.clear(),
                ),
              ),
              _TypeFilterBar(
                selected: _typeFilter,
                onChanged: (value) => setState(() => _typeFilter = value),
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Row(
                  children: [
                    _RadiusPicker(
                      radius: discovery.radiusMeters,
                      onChanged: (value) =>
                          ref.read(discoveryProvider.notifier).setRadius(value),
                    ),
                    const Spacer(),
                    Text(
                      '${visible.length} ${visible.length == 1 ? 'story' : 'stories'}',
                      style: EchoTheme.sans(
                        12.5,
                        FontWeight.w500,
                        color: EchoColors.stoneDeep,
                      ),
                    ),
                  ],
                ),
              ),
              if (discovery.notice != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: _NoticeBanner(
                    text: discovery.notice!,
                    onClose: () =>
                        ref.read(discoveryProvider.notifier).dismissNotice(),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: _StoryListBody(
            state: state,
            visible: visible,
            photoUrls: photoUrls,
            onRetry: _refreshStories,
            onTap: _openStory,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Map overlays and controls
// ---------------------------------------------------------------------------

class _StoryPin extends StatelessWidget {
  const _StoryPin({
    required this.story,
    required this.withinRadius,
    required this.onTap,
  });

  final Story story;
  final bool withinRadius;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = contentTypeColors(story.contentType);
    return Semantics(
      button: true,
      label: 'Story pin: ${story.title}',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: withinRadius ? 40 : 34,
              height: withinRadius ? 40 : 34,
              decoration: BoxDecoration(
                color: withinRadius ? EchoColors.gold : EchoColors.charcoal,
                shape: BoxShape.circle,
                border: Border.all(
                  color: EchoColors.ivoryRaised,
                  width: 2.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: EchoColors.ink.withValues(alpha: 0.32),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                contentTypeIcon(story.contentType),
                size: withinRadius ? 19 : 16,
                color: withinRadius
                    ? EchoColors.charcoal
                    : colors.background.withValues(alpha: 0.95),
              ),
            ),
            Container(
              width: 2.4,
              height: 9,
              decoration: BoxDecoration(
                color: withinRadius ? EchoColors.gold : EchoColors.charcoal,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VisitorDot extends StatelessWidget {
  const _VisitorDot({required this.simulated});

  final bool simulated;

  @override
  Widget build(BuildContext context) {
    final color = simulated ? EchoColors.gold : const Color(0xFF2F6FB0);
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: EchoColors.ivoryRaised, width: 3),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.45),
            blurRadius: 12,
            spreadRadius: 2,
          ),
        ],
      ),
    );
  }
}

class _RoundMapButton extends StatelessWidget {
  const _RoundMapButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.busy = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: EchoColors.ivoryRaised,
        shape: const CircleBorder(
          side: BorderSide(color: EchoColors.line),
        ),
        elevation: 3,
        shadowColor: EchoColors.ink.withValues(alpha: 0.25),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 42,
            height: 42,
            child: busy
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(icon, size: 20, color: EchoColors.charcoal),
          ),
        ),
      ),
    );
  }
}

class _SimulateWalkButton extends StatelessWidget {
  const _SimulateWalkButton({
    required this.walking,
    required this.targetTitle,
    required this.onPressed,
  });

  final bool walking;
  final String? targetTitle;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: walking ? EchoColors.ivoryRaised : EchoColors.charcoal,
      shape: StadiumBorder(
        side: BorderSide(
          color: walking
              ? EchoColors.gold
              : EchoColors.gold.withValues(alpha: 0.7),
          width: 1.2,
        ),
      ),
      elevation: 6,
      shadowColor: EchoColors.ink.withValues(alpha: 0.4),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                walking
                    ? Icons.stop_circle_outlined
                    : Icons.directions_walk_rounded,
                size: 19,
                color: walking ? EchoColors.goldDeep : EchoColors.goldBright,
              ),
              const SizedBox(width: 9),
              Text(
                walking ? 'Stop walk' : 'Simulate Walk',
                style: EchoTheme.sans(
                  13.5,
                  FontWeight.w600,
                  height: 1.1,
                  letterSpacing: 0.4,
                  color: walking ? EchoColors.ink : EchoColors.ivory,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RadiusPicker extends StatelessWidget {
  const _RadiusPicker({
    required this.radius,
    required this.onChanged,
    this.compact = false,
  });

  final double radius;
  final ValueChanged<double> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<double>(
      tooltip: 'Discovery radius',
      initialValue: radius,
      onSelected: onChanged,
      color: EchoColors.ivoryRaised,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: EchoColors.line),
      ),
      itemBuilder: (context) => [
        for (final choice in _radiusChoices)
          PopupMenuItem<double>(
            value: choice,
            child: Row(
              children: [
                Icon(
                  choice == radius
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  size: 18,
                  color: EchoColors.goldDeep,
                ),
                const SizedBox(width: 10),
                Text(
                  '${formatRadius(choice)} radius',
                  style: EchoTheme.sans(
                    13.5,
                    FontWeight.w500,
                    color: EchoColors.ink,
                  ),
                ),
              ],
            ),
          ),
      ],
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 12,
          vertical: compact ? 8 : 9,
        ),
        decoration: BoxDecoration(
          color: compact
              ? EchoColors.ivoryRaised.withValues(alpha: 0.96)
              : EchoColors.ivoryRaised,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: EchoColors.line),
          boxShadow: compact
              ? [
                  BoxShadow(
                    color: EchoColors.ink.withValues(alpha: 0.14),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.radar_rounded,
              size: 16,
              color: EchoColors.goldDeep,
            ),
            const SizedBox(width: 6),
            Text(
              compact ? formatRadius(radius) : 'Within ${formatRadius(radius)}',
              style: EchoTheme.sans(
                12.5,
                FontWeight.w600,
                height: 1.15,
                color: EchoColors.ink,
              ),
            ),
            const SizedBox(width: 2),
            const Icon(
              Icons.expand_more_rounded,
              size: 16,
              color: EchoColors.stoneDeep,
            ),
          ],
        ),
      ),
    );
  }
}

class _MapStatusChip extends StatelessWidget {
  const _MapStatusChip({
    required this.icon,
    required this.label,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: highlight ? EchoColors.charcoal : EchoColors.ivoryRaised,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: highlight ? EchoColors.gold : EchoColors.line,
        ),
        boxShadow: [
          BoxShadow(
            color: EchoColors.ink.withValues(alpha: 0.16),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 15,
            color: highlight ? EchoColors.goldBright : EchoColors.goldDeep,
          ),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EchoTheme.sans(
                12,
                FontWeight.w600,
                height: 1.2,
                color: highlight ? EchoColors.ivory : EchoColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoticeBanner extends StatelessWidget {
  const _NoticeBanner({required this.text, required this.onClose});

  final String text;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        color: EchoColors.charcoal.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EchoColors.gold.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: EchoColors.ink.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.info_outline_rounded,
              size: 16,
              color: EchoColors.goldBright,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: EchoTheme.sans(
                12,
                FontWeight.w400,
                height: 1.45,
                color: EchoColors.ivory,
              ),
            ),
          ),
          IconButton(
            onPressed: onClose,
            tooltip: 'Dismiss',
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
            icon: const Icon(
              Icons.close_rounded,
              size: 16,
              color: EchoColors.stoneOnDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _MapAttribution extends StatelessWidget {
  const _MapAttribution();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: EchoColors.ivoryRaised.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => launchUrl(
          Uri.parse(_osmLibertyUrl),
          mode: LaunchMode.externalApplication,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Text(
            '© OpenStreetMap contributors',
            style: EchoTheme.sans(
              10.5,
              FontWeight.w500,
              height: 1.2,
              color: EchoColors.stoneDeep,
            ),
          ),
        ),
      ),
    );
  }
}

class _FloatingMessage extends StatelessWidget {
  const _FloatingMessage({
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      decoration: BoxDecoration(
        color: EchoColors.ivoryRaised,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EchoColors.line),
        boxShadow: [
          BoxShadow(
            color: EchoColors.ink.withValues(alpha: 0.16),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              message,
              style: EchoTheme.sans(
                12.5,
                FontWeight.w500,
                height: 1.4,
                color: EchoColors.ink,
              ),
            ),
          ),
          if (onAction != null && actionLabel != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Lists, search and filters
// ---------------------------------------------------------------------------

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onClear});

  final TextEditingController controller;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      style: EchoTheme.sans(14, FontWeight.w400),
      decoration: InputDecoration(
        hintText: 'Search stories, places, eras…',
        prefixIcon: const Icon(
          Icons.search_rounded,
          size: 20,
          color: EchoColors.stoneDeep,
        ),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded, size: 18),
              ),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
      ),
    );
  }
}

class _TypeFilterBar extends StatelessWidget {
  const _TypeFilterBar({
    required this.selected,
    required this.onChanged,
    required this.padding,
  });

  final StoryContentType? selected;
  final ValueChanged<StoryContentType?> onChanged;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final options = <(StoryContentType?, String)>[
      (null, 'All'),
      (StoryContentType.historicalReference, 'Historical'),
      (StoryContentType.folklore, 'Folklore'),
      (StoryContentType.communityMemory, 'Community memory'),
    ];
    return SizedBox(
      height: 36,
      child: ListView.separated(
        padding: padding,
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final (type, label) = options[index];
          final isSelected = selected == type;
          return ChoiceChip(
            label: Text(label),
            selected: isSelected,
            onSelected: (_) => onChanged(isSelected ? null : type),
            showCheckmark: false,
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            selectedColor: EchoColors.charcoal,
            backgroundColor: EchoColors.ivoryRaised,
            side: BorderSide(
              color: isSelected ? EchoColors.charcoal : EchoColors.line,
            ),
            labelStyle: EchoTheme.sans(
              12.5,
              FontWeight.w500,
              height: 1.2,
              color: isSelected ? EchoColors.ivory : EchoColors.ink,
            ),
          );
        },
      ),
    );
  }
}

class _StoryListBody extends StatelessWidget {
  const _StoryListBody({
    required this.state,
    required this.visible,
    required this.photoUrls,
    required this.onRetry,
    required this.onTap,
    required this.padding,
  });

  final AsyncValue<PublicStoriesState> state;
  final List<NearbyStory> visible;
  final Map<String, String> photoUrls;
  final Future<void> Function() onRetry;
  final ValueChanged<Story> onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final value = state.valueOrNull;
    if (value == null) {
      if (state.hasError) {
        return ErrorState(
          title: 'Stories could not be loaded',
          message: friendlyError(state.error!),
          onRetry: onRetry,
        );
      }
      return const LoadingState(
        message: 'Gathering stories from the archive…',
      );
    }
    if (visible.isEmpty) {
      return EmptyState(
        icon: Icons.travel_explore_rounded,
        title: value.stories.isEmpty
            ? 'No stories are published yet'
            : 'No stories match',
        message: value.stories.isEmpty
            ? 'Approved stories with permission to publish will appear here. '
                  'If you have just submitted one, an editor needs to approve it first.'
            : 'Try a different word, or clear the search and filters.',
        action: OutlinedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: const Text('Refresh'),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () async {
        await onRetry();
      },
      child: ListView.separated(
        padding: padding,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: visible.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = visible[index];
          return StoryCard(
            story: item.story,
            photoUrl: item.story.photoStorageKey == null
                ? null
                : photoUrls[item.story.photoStorageKey],
            distanceMeters: item.distanceMeters,
            withinRadius: item.withinRadius,
            onTap: () => onTap(item.story),
          );
        },
      ),
    );
  }
}

class _MobileStorySheet extends StatelessWidget {
  const _MobileStorySheet({
    required this.height,
    required this.state,
    required this.visible,
    required this.photoUrls,
    required this.hasPosition,
    required this.radius,
    required this.totalCount,
    required this.onRetry,
    required this.onTap,
    required this.onShowList,
  });

  final double height;
  final AsyncValue<PublicStoriesState> state;
  final List<NearbyStory> visible;
  final Map<String, String> photoUrls;
  final bool hasPosition;
  final double radius;
  final int totalCount;
  final Future<void> Function() onRetry;
  final ValueChanged<Story> onTap;
  final VoidCallback onShowList;

  @override
  Widget build(BuildContext context) {
    final value = state.valueOrNull;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: EchoColors.ivoryRaised,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: const Border(top: BorderSide(color: EchoColors.line)),
        boxShadow: [
          BoxShadow(
            color: EchoColors.ink.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 9, bottom: 8),
              decoration: BoxDecoration(
                color: EchoColors.line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 10, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasPosition
                            ? 'Near you'
                            : (totalCount == 0
                                  ? 'Published stories'
                                  : 'Stories on the map'),
                        style: EchoTheme.serif(
                          21,
                          FontWeight.w600,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        value == null
                            ? 'Fetching the latest published stories'
                            : hasPosition
                            ? '${visible.length} shown · inside ${formatRadius(radius)} counts as here'
                            : '${visible.length} shown · tap the pin or a card',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EchoTheme.sans(
                          11.5,
                          FontWeight.w500,
                          height: 1.3,
                          color: EchoColors.stoneDeep,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: onShowList,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: EchoColors.goldDeep,
                  ),
                  icon: const Icon(Icons.view_agenda_outlined, size: 16),
                  label: const Text('List'),
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody(value)),
        ],
      ),
    );
  }

  Widget _buildBody(PublicStoriesState? value) {
    if (value == null) {
      if (state.hasError) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: _FloatingMessage(
              message: friendlyError(state.error!),
              actionLabel: 'Try again',
              onAction: onRetry,
            ),
          ),
        );
      }
      return const LoadingState(
        message: 'Gathering stories from the archive…',
        compact: true,
      );
    }
    if (visible.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            value.stories.isEmpty
                ? 'No published stories yet. Approved stories appear here.'
                : 'No stories match your search.',
            textAlign: TextAlign.center,
            style: EchoTheme.sans(
              13,
              FontWeight.w400,
              height: 1.45,
              color: EchoColors.stoneDeep,
            ),
          ),
        ),
      );
    }
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(18, 2, 18, 16),
      itemCount: visible.length,
      separatorBuilder: (_, _) => const SizedBox(width: 12),
      itemBuilder: (context, index) {
        final item = visible[index];
        return StoryCard(
          story: item.story,
          photoUrl: item.story.photoStorageKey == null
              ? null
              : photoUrls[item.story.photoStorageKey],
          distanceMeters: item.distanceMeters,
          withinRadius: item.withinRadius,
          width: 266,
          onTap: () => onTap(item.story),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom sheets
// ---------------------------------------------------------------------------

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.86;
    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 560, maxHeight: maxHeight),
          child: Container(
            margin: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: EchoColors.ivoryRaised,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: EchoColors.line),
              boxShadow: [
                BoxShadow(
                  color: EchoColors.ink.withValues(alpha: 0.3),
                  blurRadius: 32,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: SingleChildScrollView(child: child),
          ),
        ),
      ),
    );
  }
}

class _RevealSheet extends StatelessWidget {
  const _RevealSheet({
    required this.story,
    required this.photoUrl,
    required this.radiusMeters,
  });

  final Story story;
  final String? photoUrl;
  final double radiusMeters;

  @override
  Widget build(BuildContext context) {
    final place = story.place;
    return _SheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 3,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  EchoColors.goldDeep,
                  EchoColors.goldBright,
                  EchoColors.goldDeep,
                ],
              ),
            ),
          ),
          if (photoUrl != null && photoUrl!.isNotEmpty)
            EchoPhoto(url: photoUrl, height: 168),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.directions_walk_rounded,
                      size: 18,
                      color: EchoColors.goldDeep,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Overline(
                        'You stepped within ${formatRadius(radiusMeters)} — a story surfaced',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  story.title,
                  style: EchoTheme.serif(
                    29,
                    FontWeight.w600,
                    height: 1.08,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.place_outlined,
                      size: 15,
                      color: EchoColors.goldDeep,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        place == null
                            ? 'Place details unavailable'
                            : '${place.title}${place.neighborhood == null ? '' : ' · ${place.neighborhood}'}',
                        style: EchoTheme.sans(
                          13,
                          FontWeight.w500,
                          height: 1.35,
                          color: EchoColors.stoneDeep,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  story.excerpt,
                  style: EchoTheme.sans(
                    14.5,
                    FontWeight.w400,
                    height: 1.6,
                    color: EchoColors.charcoal,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ContentTypeChip(type: story.contentType),
                    StatusChip(
                      label:
                          'Editorial review: ${moderationLabel(story.moderationStatus)}',
                      foreground: EchoColors.sage,
                      background: EchoColors.sageSoft,
                      icon: Icons.verified_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('Keep exploring'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: () => Navigator.of(context).pop(true),
                        icon: const Icon(Icons.auto_stories_outlined, size: 18),
                        label: const Text('Read story & provenance'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewSheet extends StatelessWidget {
  const _PreviewSheet({required this.item, required this.photoUrl});

  final NearbyStory item;
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final story = item.story;
    final place = story.place;
    return _SheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (photoUrl != null && photoUrl!.isNotEmpty)
            EchoPhoto(url: photoUrl, height: 168)
          else
            Container(
              height: 74,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [EchoColors.paper, EchoColors.ivoryRaised],
                ),
              ),
              alignment: Alignment.center,
              child: Icon(
                contentTypeIcon(story.contentType),
                size: 30,
                color: EchoColors.goldDeep.withValues(alpha: 0.7),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ContentTypeChip(type: story.contentType),
                    const Spacer(),
                    if (item.withinRadius)
                      const StatusChip(
                        label: 'Within reach',
                        foreground: EchoColors.goldDeep,
                        background: EchoColors.goldSoft,
                        icon: Icons.radar_rounded,
                      )
                    else if (item.distanceMeters.isFinite)
                      Text(
                        '${formatDistance(item.distanceMeters)} away',
                        style: EchoTheme.sans(
                          12.5,
                          FontWeight.w600,
                          color: EchoColors.goldDeep,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  story.title,
                  style: EchoTheme.serif(27, FontWeight.w600, height: 1.08),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.place_outlined,
                      size: 15,
                      color: EchoColors.goldDeep,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        place == null
                            ? 'Place details unavailable'
                            : '${place.title}, ${place.city}',
                        style: EchoTheme.sans(
                          13,
                          FontWeight.w500,
                          color: EchoColors.stoneDeep,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  story.excerpt,
                  style: EchoTheme.sans(
                    14,
                    FontWeight.w400,
                    height: 1.6,
                    color: EchoColors.charcoal,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).pop(true),
                    icon: const Icon(Icons.auto_stories_outlined, size: 18),
                    label: const Text('Read story & provenance'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
