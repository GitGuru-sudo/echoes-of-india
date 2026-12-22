import 'package:echoes_of_india_client/echoes_of_india_client.dart';
import 'package:flutter/material.dart';

import '../core/labels.dart';
import '../core/theme.dart';
import 'common.dart';

/// Icon for a story content type.
IconData contentTypeIcon(StoryContentType type) {
  return switch (type) {
    StoryContentType.historicalReference => Icons.account_balance_outlined,
    StoryContentType.folklore => Icons.auto_stories_outlined,
    StoryContentType.communityMemory => Icons.forum_outlined,
  };
}

({Color foreground, Color background}) contentTypeColors(
  StoryContentType type,
) {
  return switch (type) {
    StoryContentType.historicalReference => (
      foreground: EchoColors.goldDeep,
      background: EchoColors.goldSoft,
    ),
    StoryContentType.folklore => (
      foreground: EchoColors.rust,
      background: EchoColors.rustSoft,
    ),
    StoryContentType.communityMemory => (
      foreground: EchoColors.sage,
      background: EchoColors.sageSoft,
    ),
  };
}

/// A small editorial label explaining what kind of account a story is.
class ContentTypeChip extends StatelessWidget {
  const ContentTypeChip({super.key, required this.type});

  final StoryContentType type;

  @override
  Widget build(BuildContext context) {
    final colors = contentTypeColors(type);
    return StatusChip(
      label: contentTypeBadge(type),
      foreground: colors.foreground,
      background: colors.background,
      icon: contentTypeIcon(type),
      borderColor: colors.foreground.withValues(alpha: 0.22),
    );
  }
}

/// Elegant, compact story card used in the discovery list, the mobile carousel
/// and "My submissions".
class StoryCard extends StatelessWidget {
  const StoryCard({
    super.key,
    required this.story,
    this.photoUrl,
    this.distanceMeters,
    this.withinRadius = false,
    this.width,
    this.onTap,
    this.showStatus = false,
  });

  final Story story;
  final String? photoUrl;
  final double? distanceMeters;
  final bool withinRadius;
  final double? width;
  final VoidCallback? onTap;
  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    final place = story.place;
    final card = Material(
      color: EchoColors.ivoryRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: withinRadius ? EchoColors.gold : EchoColors.line,
          width: withinRadius ? 1.4 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 76,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (photoUrl != null && photoUrl!.isNotEmpty)
                    EchoPhoto(url: photoUrl)
                  else
                    _DecorativeCover(type: story.contentType),
                  Positioned(
                    left: 10,
                    top: 10,
                    child: ContentTypeChip(type: story.contentType),
                  ),
                  if (showStatus)
                    Positioned(
                      right: 10,
                      top: 10,
                      child: ModerationChip(status: story.moderationStatus),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    story.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: EchoTheme.serif(
                      20,
                      FontWeight.w600,
                      height: 1.13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.place_outlined,
                        size: 14,
                        color: EchoColors.goldDeep,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          place == null
                              ? 'Place details unavailable'
                              : '${place.title}${place.neighborhood == null ? '' : ' · ${place.neighborhood}'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EchoTheme.sans(
                            12.5,
                            FontWeight.w500,
                            height: 1.3,
                            color: EchoColors.stoneDeep,
                          ),
                        ),
                      ),
                      if (withinRadius) ...[
                        const SizedBox(width: 6),
                        _HerePill(radiusText: null),
                      ] else if (distanceMeters != null &&
                          distanceMeters!.isFinite) ...[
                        const SizedBox(width: 6),
                        Text(
                          formatDistance(distanceMeters!),
                          style: EchoTheme.sans(
                            12,
                            FontWeight.w600,
                            height: 1.2,
                            color: EchoColors.goldDeep,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    story.excerpt,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: EchoTheme.sans(
                      13,
                      FontWeight.w400,
                      height: 1.5,
                      color: EchoColors.charcoal.withValues(alpha: 0.82),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (width != null) return SizedBox(width: width, child: card);
    return card;
  }
}

class _HerePill extends StatelessWidget {
  const _HerePill({this.radiusText});

  final String? radiusText;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: EchoColors.goldSoft,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: EchoColors.gold.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: EchoColors.gold,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            'Within reach',
            style: EchoTheme.sans(
              10.5,
              FontWeight.w600,
              height: 1.1,
              letterSpacing: 0.2,
              color: EchoColors.goldDeep,
            ),
          ),
        ],
      ),
    );
  }
}

class _DecorativeCover extends StatelessWidget {
  const _DecorativeCover({required this.type});

  final StoryContentType type;

  @override
  Widget build(BuildContext context) {
    final colors = contentTypeColors(type);
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colors.background,
                EchoColors.paper,
                EchoColors.ivoryRaised,
              ],
            ),
          ),
        ),
        Positioned(
          right: -18,
          top: -22,
          child: Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: colors.foreground.withValues(alpha: 0.16),
                width: 1.2,
              ),
            ),
          ),
        ),
        Positioned(
          right: 8,
          bottom: -26,
          child: Icon(
            contentTypeIcon(type),
            size: 92,
            color: colors.foreground.withValues(alpha: 0.11),
          ),
        ),
      ],
    );
  }
}

/// Pill showing the moderation status of a story.
class ModerationChip extends StatelessWidget {
  const ModerationChip({super.key, required this.status, this.onDark = false});

  final ModerationStatus status;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final (foreground, background) = switch (status) {
      ModerationStatus.pending => (
        EchoColors.goldDeep,
        EchoColors.goldSoft,
      ),
      ModerationStatus.approved => (EchoColors.sage, EchoColors.sageSoft),
      ModerationStatus.rejected => (EchoColors.rust, EchoColors.rustSoft),
    };
    final icon = switch (status) {
      ModerationStatus.pending => Icons.hourglass_top_rounded,
      ModerationStatus.approved => Icons.check_circle_outline_rounded,
      ModerationStatus.rejected => Icons.block_outlined,
    };
    return StatusChip(
      label: moderationShort(status),
      foreground: foreground,
      background: background,
      icon: icon,
      borderColor: foreground.withValues(alpha: 0.25),
    );
  }
}
