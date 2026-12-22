import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/theme.dart';

/// A minimal editorial emblem: a gold ring, a deep charcoal lozenge and a
/// single gold point — a "place marker" seen through a heritage lens.
class EchoEmblem extends StatelessWidget {
  const EchoEmblem({super.key, this.size = 34, this.onDark = true});

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _EmblemPainter(onDark: onDark)),
    );
  }
}

class _EmblemPainter extends CustomPainter {
  const _EmblemPainter({required this.onDark});

  final bool onDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.07
      ..color = EchoColors.gold;
    canvas.drawCircle(center, radius * 0.92, ring);

    final inner = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.045
      ..color = EchoColors.gold.withValues(alpha: 0.55);
    canvas.drawCircle(center, radius * 0.64, inner);

    final diamond = Path()
      ..moveTo(center.dx, center.dy - radius * 0.5)
      ..lineTo(center.dx + radius * 0.5, center.dy)
      ..lineTo(center.dx, center.dy + radius * 0.5)
      ..lineTo(center.dx - radius * 0.5, center.dy)
      ..close();
    canvas.drawPath(
      diamond,
      Paint()
        ..style = PaintingStyle.fill
        ..color = onDark ? EchoColors.ink : EchoColors.charcoal,
    );
    canvas.drawPath(
      diamond,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.055
        ..color = EchoColors.gold,
    );
    canvas.drawCircle(
      center,
      radius * 0.105,
      Paint()..color = EchoColors.goldBright,
    );
  }

  @override
  bool shouldRepaint(covariant _EmblemPainter oldDelegate) =>
      oldDelegate.onDark != onDark;
}

/// Brand lock-up used on the dark navigation panel and on light headers.
class EchoWordmark extends StatelessWidget {
  const EchoWordmark({
    super.key,
    this.onDark = true,
    this.compact = false,
    this.showTagline = false,
  });

  final bool onDark;
  final bool compact;
  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    final titleColor = onDark ? EchoColors.ivory : EchoColors.ink;
    final taglineColor = onDark ? EchoColors.stoneOnDark : EchoColors.stoneDeep;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        EchoEmblem(size: compact ? 28 : 38, onDark: onDark),
        SizedBox(width: compact ? 8 : 12),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ECHOES OF INDIA',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EchoTheme.sans(
                  compact ? 12 : 14,
                  FontWeight.w600,
                  height: 1.1,
                  letterSpacing: compact ? 2.0 : 2.8,
                  color: titleColor,
                ),
              ),
              if (showTagline) ...[
                const SizedBox(height: 3),
                Text(
                  'Stories hidden in the place you stand.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: EchoTheme.serif(
                    15,
                    FontWeight.w500,
                    height: 1.2,
                    italic: true,
                    color: taglineColor,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class Overline extends StatelessWidget {
  const Overline(this.text, {super.key, this.color = EchoColors.goldDeep});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: EchoTheme.overline(color: color),
    );
  }
}

class GoldRule extends StatelessWidget {
  const GoldRule({super.key, this.width = 44, this.color = EchoColors.gold});

  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 2,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

/// Compact pill used for statuses, kinds and metadata.
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    required this.foreground,
    required this.background,
    this.icon,
    this.borderColor,
  });

  final String label;
  final Color foreground;
  final Color background;
  final IconData? icon;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: borderColor ?? foreground.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: foreground),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EchoTheme.sans(
                11.5,
                FontWeight.w600,
                height: 1.1,
                letterSpacing: 0.3,
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LoadingState extends StatelessWidget {
  const LoadingState({
    super.key,
    this.message = 'Loading…',
    this.compact = false,
  });

  final String message;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(compact ? 16 : 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(strokeWidth: 2.4),
            ),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: EchoTheme.sans(
                13.5,
                FontWeight.w500,
                color: EchoColors.stoneDeep,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 24,
          vertical: compact ? 20 : 40,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: EchoColors.paper,
                  shape: BoxShape.circle,
                  border: Border.all(color: EchoColors.line),
                ),
                child: Icon(icon, color: EchoColors.goldDeep, size: 26),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: EchoTheme.serif(
                  compact ? 22 : 26,
                  FontWeight.w600,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: EchoTheme.sans(
                  14,
                  FontWeight.w400,
                  height: 1.55,
                  color: EchoColors.stoneDeep,
                ),
              ),
              if (action != null) ...[const SizedBox(height: 18), action!],
            ],
          ),
        ),
      ),
    );
  }
}

class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.message,
    this.title = 'Something went wrong',
    this.onRetry,
    this.retryLabel = 'Try again',
    this.compact = false,
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.wifi_tethering_error_rounded,
      title: title,
      message: message,
      compact: compact,
      action: onRetry == null
          ? null
          : OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(retryLabel),
            ),
    );
  }
}

/// Shown when the catalog or a screen is reading from the on-device copy
/// because the server could not be reached.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({
    super.key,
    required this.message,
    this.onRetry,
    this.onDark = false,
  });

  final String message;
  final VoidCallback? onRetry;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final background = onDark ? EchoColors.charcoalSoft : EchoColors.goldSoft;
    final foreground = onDark ? EchoColors.ivory : EchoColors.ink;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: onDark ? EchoColors.charcoalLine : EchoColors.gold,
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_rounded, size: 18, color: foreground),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: EchoTheme.sans(
                12.5,
                FontWeight.w500,
                height: 1.4,
                color: foreground,
              ),
            ),
          ),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(
                foregroundColor: foreground,
                visualDensity: VisualDensity.compact,
              ),
              child: const Text('Retry'),
            ),
        ],
      ),
    );
  }
}

/// Network image with a graceful loading shimmer, a quiet placeholder when
/// there is no photo, and a fallback when the image cannot load offline.
class EchoPhoto extends StatelessWidget {
  const EchoPhoto({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholderIcon = Icons.photo_camera_back_outlined,
    this.alignment = Alignment.center,
  });

  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final IconData placeholderIcon;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (url == null || url!.isEmpty) {
      child = _placeholder();
    } else {
      child = CachedNetworkImage(
        imageUrl: url!,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        fadeInDuration: const Duration(milliseconds: 260),
        placeholder: (context, _) => _placeholder(loading: true),
        errorWidget: (context, _, _) => _placeholder(),
      );
    }
    if (borderRadius != null) {
      child = ClipRRect(borderRadius: borderRadius!, child: child);
    }
    if (width != null || height != null) {
      return SizedBox(width: width, height: height, child: child);
    }
    return child;
  }

  Widget _placeholder({bool loading = false}) {
    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [EchoColors.paper, EchoColors.ivoryRaised],
        ),
      ),
      alignment: Alignment.center,
      child: loading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(placeholderIcon, color: EchoColors.stone, size: 26),
    );
  }
}

/// Shared page header used by the tab screens on mobile and desktop panels.
class EchoPageHeader extends StatelessWidget {
  const EchoPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.overline = 'Echoes of India',
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(20, 14, 20, 10),
  });

  final String title;
  final String? subtitle;
  final String overline;
  final Widget? trailing;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const EchoEmblem(size: 20),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        overline.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EchoTheme.overline(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: EchoTheme.serif(
                    32,
                    FontWeight.w600,
                    height: 1.05,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 5),
                  Text(
                    subtitle!,
                    style: EchoTheme.sans(
                      13.5,
                      FontWeight.w400,
                      height: 1.45,
                      color: EchoColors.stoneDeep,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
        ],
      ),
    );
  }
}

/// Full-screen or inline prompt used when a contributor or moderator needs
/// to sign in first.
class SignInPromptCard extends StatelessWidget {
  const SignInPromptCard({
    super.key,
    required this.title,
    required this.message,
    required this.onPressed,
    this.icon = Icons.lock_outline_rounded,
  });

  final String title;
  final String message;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: icon,
      title: title,
      message: message,
      action: FilledButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.login_rounded, size: 18),
        label: const Text('Sign in to continue'),
      ),
    );
  }
}
