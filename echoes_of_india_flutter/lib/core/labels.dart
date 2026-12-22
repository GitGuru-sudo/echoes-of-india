import 'dart:async';
import 'dart:math' as math;

import 'package:echoes_of_india_client/echoes_of_india_client.dart';

// ---------------------------------------------------------------------------
// Story content type
// ---------------------------------------------------------------------------

String contentTypeLabel(StoryContentType type) {
  return switch (type) {
    StoryContentType.historicalReference => 'Historical reference',
    StoryContentType.folklore => 'Folklore',
    StoryContentType.communityMemory => 'Community memory',
  };
}

String contentTypeBadge(StoryContentType type) {
  return switch (type) {
    StoryContentType.historicalReference => 'Historical',
    StoryContentType.folklore => 'Folklore',
    StoryContentType.communityMemory => 'Community memory',
  };
}

/// Explains how the story should be read. Folklore and memories are always
/// presented as attributed accounts, never as established fact.
String contentTypeMeaning(StoryContentType type) {
  return switch (type) {
    StoryContentType.historicalReference =>
      'Drawn from a named historical or archival source. Even a documented '
          'account can be incomplete or debated by historians.',
    StoryContentType.folklore =>
      'An attributed traditional tale told about this place. It is cultural '
          'memory, not a verified historical record.',
    StoryContentType.communityMemory =>
      'An attributed personal or neighbourhood memory. It reflects lived '
          'experience, not an official history.',
  };
}

// ---------------------------------------------------------------------------
// Where the wording came from
// ---------------------------------------------------------------------------

String sourceKindLabel(StorySourceKind kind) {
  return switch (kind) {
    StorySourceKind.historicalRecord => 'Archive or site record',
    StorySourceKind.publication => 'Published work',
    StorySourceKind.oralTradition => 'Oral tradition',
    StorySourceKind.personalMemory => 'Personal memory',
    StorySourceKind.illustrativeDemo => 'Written for this demo',
  };
}

String sourceKindHint(StorySourceKind kind) {
  return switch (kind) {
    StorySourceKind.historicalRecord =>
      'A museum, archive, ASI notice or official site record',
    StorySourceKind.publication =>
      'A book, journal article, newspaper or website',
    StorySourceKind.oralTradition => 'A tale or saying told by people',
    StorySourceKind.personalMemory =>
      'Your own or someone’s remembered experience',
    StorySourceKind.illustrativeDemo => 'Invented sample text — not accepted',
  };
}

/// Source kinds a contributor can choose. Invented sample text is reserved for
/// the curated demo data and is never accepted from the public form.
const contributorSourceKinds = <StorySourceKind>[
  StorySourceKind.personalMemory,
  StorySourceKind.oralTradition,
  StorySourceKind.publication,
  StorySourceKind.historicalRecord,
];

// ---------------------------------------------------------------------------
// Editorial review
// ---------------------------------------------------------------------------

String moderationLabel(ModerationStatus status) {
  return switch (status) {
    ModerationStatus.pending => 'Pending review',
    ModerationStatus.approved => 'Approved to publish',
    ModerationStatus.rejected => 'Rejected — held back',
  };
}

String moderationShort(ModerationStatus status) {
  return switch (status) {
    ModerationStatus.pending => 'Pending',
    ModerationStatus.approved => 'Approved',
    ModerationStatus.rejected => 'Rejected',
  };
}

String moderationMeaning(ModerationStatus status) {
  return switch (status) {
    ModerationStatus.pending =>
      'An editor has not yet decided whether this story may appear on the '
          'public map. It is not visible to the public.',
    ModerationStatus.approved =>
      'An editor allowed this story on the public map. That is a publishing '
          'decision — not a finding that the account is factually or '
          'historically accurate.',
    ModerationStatus.rejected =>
      'An editor held this story back from publication. That may be about '
          'permission, sourcing or clarity. It is not a verdict on the past.',
  };
}

// ---------------------------------------------------------------------------
// Permission to publish
// ---------------------------------------------------------------------------

String permissionLabel(PermissionBasis basis) {
  return switch (basis) {
    PermissionBasis.contributorGranted => 'Contributor grants permission',
    PermissionBasis.rightsHolderGranted => 'Rights holder permission recorded',
    PermissionBasis.publicDomain => 'Public-domain / openly licensed source',
    PermissionBasis.unclear => 'Permission not established',
  };
}

String permissionShort(PermissionBasis basis) {
  return switch (basis) {
    PermissionBasis.contributorGranted => 'Contributor permission',
    PermissionBasis.rightsHolderGranted => 'Rights holder permission',
    PermissionBasis.publicDomain => 'Public domain / open licence',
    PermissionBasis.unclear => 'Not established',
  };
}

String permissionMeaning(PermissionBasis basis) {
  return switch (basis) {
    PermissionBasis.contributorGranted =>
      'The contributor states that the wording is theirs to share and agrees '
          'to publish it. This says nothing about whether the account is true.',
    PermissionBasis.rightsHolderGranted =>
      'The contributor recorded that permission was obtained from the person '
          'who holds the rights to the account or photograph.',
    PermissionBasis.publicDomain =>
      'The source is public-domain or openly licensed. Attribution is still '
          'required and accuracy is not implied.',
    PermissionBasis.unclear =>
      'The right to publish is not established. The story cannot appear on the '
          'public map until it is.',
  };
}

/// Permission choices offered to contributors. `unclear` is shown with its
/// explanation so the contributor understands that the story will stay off
/// the map until rights are clear.
String permissionSummary(PermissionBasis basis, bool permissionGranted) {
  if (!permissionGranted || basis == PermissionBasis.unclear) {
    return 'Permission not established — cannot be published';
  }
  return 'Permission recorded — ${permissionShort(basis).toLowerCase()}';
}

// ---------------------------------------------------------------------------
// Places
// ---------------------------------------------------------------------------

String placeCategoryLabel(PlaceCategory category) {
  return switch (category) {
    PlaceCategory.heritage => 'Heritage site',
    PlaceCategory.markets => 'Market or old shop',
    PlaceCategory.food => 'Food & street life',
    PlaceCategory.crafts => 'Art & craft',
    PlaceCategory.streets => 'Street or hidden corner',
    PlaceCategory.community => 'Community place',
  };
}

// ---------------------------------------------------------------------------
// Formatting helpers
// ---------------------------------------------------------------------------

String formatDistance(double meters) {
  if (meters < 10) return '${meters.toStringAsFixed(1)} m';
  if (meters < 1000) return '${meters.round()} m';
  final km = meters / 1000;
  if (km < 10) return '${km.toStringAsFixed(2)} km';
  return '${km.toStringAsFixed(1)} km';
}

String formatRadius(double meters) {
  if (meters < 1000) return '${meters.round()} m';
  return '${(meters / 1000).toStringAsFixed(meters % 1000 == 0 ? 0 : 1)} km';
}

String formatCoordinates(double latitude, double longitude) {
  final ns = latitude >= 0 ? 'N' : 'S';
  final ew = longitude >= 0 ? 'E' : 'W';
  return '${latitude.abs().toStringAsFixed(4)}° $ns, '
      '${longitude.abs().toStringAsFixed(4)}° $ew';
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _two(int value) => value.toString().padLeft(2, '0');

String formatDate(DateTime? value) {
  if (value == null) return '—';
  final local = value.toLocal();
  return '${local.day} ${_months[local.month - 1]} ${local.year}, '
      '${local.hour % 12 == 0 ? 12 : local.hour % 12}:${_two(local.minute)} '
      '${local.hour >= 12 ? 'PM' : 'AM'}';
}

String formatShortDate(DateTime value) {
  final local = value.toLocal();
  return '${local.day} ${_months[local.month - 1]} ${local.year}';
}

String timeAgo(DateTime? value) {
  if (value == null) return '';
  final diff = DateTime.now().difference(value.toLocal());
  if (diff.inSeconds < 60) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
  if (diff.inHours < 24) return '${diff.inHours} h ago';
  if (diff.inDays < 7) return '${diff.inDays} d ago';
  return formatShortDate(value);
}

// ---------------------------------------------------------------------------
// Geography (place-level coordinates only; nothing is stored on the server
// about where a visitor is standing)
// ---------------------------------------------------------------------------

const double _earthRadiusMeters = 6371000;

double distanceMeters(double lat1, double lng1, double lat2, double lng2) {
  double rad(double deg) => deg * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  return 2 * _earthRadiusMeters * math.asin(math.min(1, math.sqrt(a)));
}

/// A point [meters] away from ([lat], [lng]) in the given [bearingDegrees]
/// (0 = north, 90 = east).
({double latitude, double longitude}) offsetLatLng(
  double lat,
  double lng,
  double meters,
  double bearingDegrees,
) {
  final bearing = bearingDegrees * math.pi / 180;
  final dLat = (meters * math.cos(bearing)) / 111320;
  final cosLat = math.cos(lat * math.pi / 180).abs().clamp(0.01, 1.0);
  final dLng = (meters * math.sin(bearing)) / (111320 * cosLat);
  return (latitude: lat + dLat, longitude: lng + dLng);
}

// ---------------------------------------------------------------------------
// Human-friendly errors
// ---------------------------------------------------------------------------

bool isNetworkFailure(Object error) {
  if (error is ServerpodClientNetworkException) return true;
  if (error is TimeoutException) return true;
  final text = error.toString().toLowerCase();
  const needles = [
    'socketexception',
    'failed host lookup',
    'connection refused',
    'connection closed',
    'connection reset',
    'connection timed out',
    'network is unreachable',
    'clientexception',
    'xmlhttprequest error',
    'failed to fetch',
    'err_connection',
    'err_internet_disconnected',
    'err_name_not_resolved',
    'networkerror',
    'dioexception',
    'load failed',
  ];
  return needles.any(text.contains);
}

String friendlyError(Object error) {
  if (error is StoryValidationException) return error.message;
  if (error is ServerpodClientUnauthorized) {
    return 'Please sign in to continue.';
  }
  if (error is ServerpodClientForbidden) {
    return 'You do not have access to do that.';
  }
  if (error is ServerpodClientHttpException) {
    return switch (error.statusCode) {
      400 || 422 =>
        'Some details were not accepted. Please check the form and '
            'try again.',
      401 => 'Please sign in to continue.',
      403 => 'You do not have access to do that.',
      404 => 'That item could not be found. It may have been removed.',
      408 || 429 =>
        'The server is receiving a lot of requests right now. Please wait a '
            'moment and try again.',
      413 =>
        'That photograph is too large for the server to accept. Please choose '
            'a smaller one.',
      >= 500 =>
        'The Echoes server ran into a problem. Your data is safe — please try '
            'again in a moment.',
      _ => 'The request could not be completed. Please try again.',
    };
  }
  if (isNetworkFailure(error)) {
    return 'You appear to be offline, or the server cannot be reached. '
        'Check your connection and try again.';
  }
  final text = error.toString();
  if (text.contains('StoryValidationException')) {
    final match = RegExp(r'message: (.*)\)$').firstMatch(text);
    if (match != null) return match.group(1)!;
  }
  return 'Something went wrong. Please try again.';
}

/// The host part of a URL, for compact link labels.
String urlHost(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null || uri.host.isEmpty) return url;
  final host = uri.host.startsWith('www.') ? uri.host.substring(4) : uri.host;
  return uri.path.length > 1 ? '$host${uri.path}' : host;
}
