import 'dart:math' as math;

import 'package:echoes_of_india_client/echoes_of_india_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/labels.dart';
import '../core/theme.dart';
import '../data/discovery.dart';
import '../data/providers.dart';
import '../widgets/common.dart';
import '../widgets/provenance_card.dart';
import '../widgets/story_card.dart';

/// Feature 2 — story detail with a transparent provenance card.
class StoryDetailScreen extends ConsumerWidget {
  const StoryDetailScreen({super.key, required this.story});

  final Story story;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(publicStoriesProvider).valueOrNull;
    final current =
        (story.id == null ? null : catalog?.byId[story.id]) ?? story;
    final photoKey = current.photoStorageKey;
    final photoUrl = photoKey == null || photoKey.isEmpty
        ? null
        : (catalog?.photoUrls[photoKey] ??
              ref.watch(photoUrlProvider(photoKey)).valueOrNull);
    final discovery = ref.watch(discoveryProvider);
    final place = current.place;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 760;

    double? distance;
    if (place != null && discovery.position != null) {
      distance = distanceMeters(
        discovery.position!.latitude,
        discovery.position!.longitude,
        place.latitude,
        place.longitude,
      );
    }

    return Scaffold(
      backgroundColor: EchoColors.ivory,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _Hero(
              story: current,
              photoUrl: photoUrl,
              isWide: isWide,
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    isWide ? 40 : 20,
                    isWide ? 34 : 24,
                    isWide ? 40 : 20,
                    56,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Lead(excerpt: current.excerpt),
                      const SizedBox(height: 22),
                      _FactStrip(
                        story: current,
                        distanceMeters: distance,
                      ),
                      const SizedBox(height: 30),
                      const Overline('The story'),
                      const SizedBox(height: 10),
                      _Narrative(text: current.narrative),
                      const SizedBox(height: 28),
                      _KindNote(type: current.contentType),
                      const SizedBox(height: 34),
                      ProvenanceCard(story: current),
                      const SizedBox(height: 26),
                      _FooterNote(story: current),
                      const SizedBox(height: 22),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(Icons.arrow_back_rounded, size: 18),
                          label: const Text('Back to exploring'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.story,
    required this.photoUrl,
    required this.isWide,
  });

  final Story story;
  final String? photoUrl;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final place = story.place;
    final height = isWide ? 440.0 : 350.0;
    final hasPhoto = photoUrl != null && photoUrl!.isNotEmpty;
    final colors = contentTypeColors(story.contentType);

    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (hasPhoto)
            EchoPhoto(url: photoUrl, fit: BoxFit.cover)
          else
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    EchoColors.charcoal,
                    EchoColors.ink,
                    Color.lerp(EchoColors.ink, colors.foreground, 0.22)!,
                  ],
                ),
              ),
              child: const CustomPaint(painter: _HeritagePatternPainter()),
            ),
          // Legibility gradient behind the title.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.42, 0.72, 1.0],
                colors: [
                  EchoColors.ink.withValues(alpha: 0.45),
                  EchoColors.ink.withValues(alpha: 0.08),
                  EchoColors.ink.withValues(alpha: 0.62),
                  EchoColors.ink.withValues(alpha: 0.94),
                ],
              ),
            ),
          ),
          // Back button.
          Positioned(
            left: 12,
            top: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Material(
                  color: EchoColors.ivoryRaised.withValues(alpha: 0.94),
                  shape: const CircleBorder(),
                  elevation: 2,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).maybePop(),
                    child: const SizedBox(
                      width: 42,
                      height: 42,
                      child: Icon(
                        Icons.arrow_back_rounded,
                        size: 20,
                        color: EchoColors.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Title block.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    isWide ? 40 : 20,
                    0,
                    isWide ? 40 : 20,
                    24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _HeroChip(
                            icon: contentTypeIcon(story.contentType),
                            label: contentTypeLabel(story.contentType),
                          ),
                          if (story.eraLabel != null &&
                              story.eraLabel!.trim().isNotEmpty)
                            _HeroChip(
                              icon: Icons.hourglass_empty_rounded,
                              label: story.eraLabel!.trim(),
                            ),
                          if (story.isCuratedDemo)
                            const _HeroChip(
                              icon: Icons.collections_bookmark_outlined,
                              label: 'Curated demo story',
                            )
                          else
                            const _HeroChip(
                              icon: Icons.group_outlined,
                              label: 'Community contribution',
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        story.title,
                        style: EchoTheme.serif(
                          isWide ? 54 : 36,
                          FontWeight.w600,
                          height: 1.0,
                          color: EchoColors.ivory,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(
                            Icons.place_outlined,
                            size: 17,
                            color: EchoColors.goldBright,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              place == null
                                  ? 'Place details unavailable'
                                  : [
                                      place.title,
                                      if (place.neighborhood != null &&
                                          place.neighborhood!.trim().isNotEmpty)
                                        place.neighborhood!.trim(),
                                      place.city,
                                    ].join(' · '),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: EchoTheme.sans(
                                14,
                                FontWeight.w500,
                                height: 1.35,
                                color: EchoColors.ivory.withValues(alpha: 0.92),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroChip extends StatelessWidget {
  const _HeroChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: EchoColors.ink.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: EchoColors.gold.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: EchoColors.goldBright),
          const SizedBox(width: 6),
          Text(
            label,
            style: EchoTheme.sans(
              11.5,
              FontWeight.w600,
              height: 1.15,
              letterSpacing: 0.3,
              color: EchoColors.ivory,
            ),
          ),
        ],
      ),
    );
  }
}

/// Quiet line-art of concentric arches and rings, drawn in antique gold over
/// the dark hero when a story has no cover photograph.
class _HeritagePatternPainter extends CustomPainter {
  const _HeritagePatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final gold = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = EchoColors.gold.withValues(alpha: 0.28);
    final soft = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..color = EchoColors.gold.withValues(alpha: 0.14);

    final center = Offset(size.width * 0.72, size.height * 0.46);
    final unit = math.min(size.width, size.height);

    // Concentric rings.
    for (var i = 1; i <= 5; i++) {
      canvas.drawCircle(center, unit * 0.12 * i, i.isEven ? soft : gold);
    }

    // Pointed heritage arch outlines.
    for (var i = 0; i < 3; i++) {
      final w = unit * (0.34 + i * 0.16);
      final h = unit * (0.5 + i * 0.2);
      final baseY = center.dy + h * 0.5;
      final topY = center.dy - h * 0.5;
      final path = Path()
        ..moveTo(center.dx - w / 2, baseY)
        ..lineTo(center.dx - w / 2, center.dy - h * 0.12)
        ..quadraticBezierTo(
          center.dx - w * 0.46,
          topY + h * 0.16,
          center.dx,
          topY,
        )
        ..quadraticBezierTo(
          center.dx + w * 0.46,
          topY + h * 0.16,
          center.dx + w / 2,
          center.dy - h * 0.12,
        )
        ..lineTo(center.dx + w / 2, baseY);
      canvas.drawPath(path, i.isEven ? gold : soft);
    }

    // A small central lozenge.
    final r = unit * 0.035;
    final diamond = Path()
      ..moveTo(center.dx, center.dy - r)
      ..lineTo(center.dx + r, center.dy)
      ..lineTo(center.dx, center.dy + r)
      ..lineTo(center.dx - r, center.dy)
      ..close();
    canvas.drawPath(
      diamond,
      Paint()..color = EchoColors.gold.withValues(alpha: 0.5),
    );
  }

  @override
  bool shouldRepaint(covariant _HeritagePatternPainter oldDelegate) => false;
}

class _Lead extends StatelessWidget {
  const _Lead({required this.excerpt});

  final String excerpt;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 16),
      decoration: const BoxDecoration(
        border: Border(
          left: BorderSide(color: EchoColors.gold, width: 3),
        ),
      ),
      child: Text(
        excerpt,
        style: EchoTheme.serif(
          23,
          FontWeight.w500,
          height: 1.34,
          italic: true,
          color: EchoColors.charcoal,
        ),
      ),
    );
  }
}

class _FactStrip extends StatelessWidget {
  const _FactStrip({required this.story, required this.distanceMeters});

  final Story story;
  final double? distanceMeters;

  @override
  Widget build(BuildContext context) {
    final place = story.place;
    final facts = <({IconData icon, String label, String value})>[
      if (place != null)
        (
          icon: Icons.place_outlined,
          label: 'Place',
          value: [
            place.title,
            if (place.neighborhood != null &&
                place.neighborhood!.trim().isNotEmpty)
              place.neighborhood!.trim(),
            place.city,
          ].join(', '),
        ),
      if (place != null)
        (
          icon: Icons.explore_outlined,
          label: 'Coordinates',
          value: formatCoordinates(place.latitude, place.longitude),
        ),
      if (distanceMeters != null && distanceMeters!.isFinite)
        (
          icon: Icons.near_me_outlined,
          label: 'From where you are',
          value: formatDistance(distanceMeters!),
        ),
      (
        icon: Icons.edit_outlined,
        label: 'Contributed by',
        value: story.contributorName,
      ),
      (
        icon: Icons.schedule_rounded,
        label: 'Submitted',
        value: formatShortDate(story.submittedAt),
      ),
      if (story.sourceKind == StorySourceKind.illustrativeDemo)
        (
          icon: Icons.auto_awesome_outlined,
          label: 'Provenance note',
          value: 'Sample wording written for the demo',
        ),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: EchoColors.ivoryRaised,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: EchoColors.line),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 680 ? 3 : 2;
          final width =
              (constraints.maxWidth - 16 - (columns - 1) * 8) / columns;
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final fact in facts)
                SizedBox(
                  width: width,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
                    decoration: BoxDecoration(
                      color: EchoColors.ivory,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              fact.icon,
                              size: 14,
                              color: EchoColors.goldDeep,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                fact.label.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: EchoTheme.sans(
                                  10,
                                  FontWeight.w600,
                                  height: 1.2,
                                  letterSpacing: 1.2,
                                  color: EchoColors.stoneDeep,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          fact.value,
                          style: EchoTheme.sans(
                            13,
                            FontWeight.w500,
                            height: 1.35,
                            color: EchoColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Narrative extends StatelessWidget {
  const _Narrative({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final paragraphs = text
        .split(RegExp(r'\n\s*\n'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < paragraphs.length; i++) ...[
          if (i > 0) const SizedBox(height: 16),
          Text(
            paragraphs[i],
            style: EchoTheme.sans(
              16,
              FontWeight.w400,
              height: 1.72,
              color: EchoColors.charcoal,
            ),
          ),
        ],
      ],
    );
  }
}

class _KindNote extends StatelessWidget {
  const _KindNote({required this.type});

  final StoryContentType type;

  @override
  Widget build(BuildContext context) {
    final colors = contentTypeColors(type);
    final attributed =
        type == StoryContentType.folklore ||
        type == StoryContentType.communityMemory;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: EchoColors.ivoryRaised,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: EchoColors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: colors.background,
              shape: BoxShape.circle,
            ),
            child: Icon(
              contentTypeIcon(type),
              size: 19,
              color: colors.foreground,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attributed
                      ? '${contentTypeLabel(type)} — an attributed account'
                      : '${contentTypeLabel(type)} — drawn from a source',
                  style: EchoTheme.sans(
                    13.5,
                    FontWeight.w600,
                    height: 1.35,
                    color: EchoColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  contentTypeMeaning(type),
                  style: EchoTheme.sans(
                    13,
                    FontWeight.w400,
                    height: 1.55,
                    color: EchoColors.stoneDeep,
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

class _FooterNote extends StatelessWidget {
  const _FooterNote({required this.story});

  final Story story;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 1),
          child: Icon(
            Icons.lightbulb_outline_rounded,
            size: 16,
            color: EchoColors.goldDeep,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Echoes of India records where a story came from, whether an editor '
            'allowed it on the map, and whether permission to publish exists. '
            'Those are three different questions, and none of them is a '
            'certificate of historical truth.'
            '${story.id == null ? '' : ' Story reference #${story.id}.'}',
            style: EchoTheme.sans(
              12.5,
              FontWeight.w400,
              height: 1.55,
              color: EchoColors.stoneDeep,
            ),
          ),
        ),
      ],
    );
  }
}
