/// A small in-memory sliding-window rate limiter.
///
/// It protects the MVP backend from accidental floods and passcode guessing.
/// State lives in a single server process; deployments that run several
/// server instances should move these counters to a shared store (for example
/// Redis, which Serverpod can connect to via `redis:` in the config).
class RateLimiter {
  RateLimiter({
    required this.maxRequests,
    required this.window,
    DateTime Function()? clock,
  }) : _clock = clock ?? (() => DateTime.now().toUtc());

  /// Maximum number of allowed events inside [window] for one key.
  final int maxRequests;

  /// Length of the sliding window.
  final Duration window;

  final DateTime Function() _clock;
  final Map<String, List<DateTime>> _events = {};
  int _writesSinceSweep = 0;

  /// Returns `true` when the event is allowed, `false` when the key has used
  /// up its allowance. Allowed events are recorded.
  bool tryAcquire(String key) {
    final now = _clock();
    _sweepIfNeeded(now);
    final events = _events.putIfAbsent(key, () => <DateTime>[]);
    events.removeWhere((at) => now.difference(at) >= window);
    if (events.length >= maxRequests) return false;
    events.add(now);
    return true;
  }

  /// How long [key] has to wait before another event is allowed, or `null`
  /// when it may proceed now. Does not record an event.
  Duration? retryAfter(String key) {
    final now = _clock();
    final events = _events[key];
    if (events == null) return null;
    events.removeWhere((at) => now.difference(at) >= window);
    if (events.length < maxRequests) return null;
    final oldest = events.first;
    return window - now.difference(oldest);
  }

  /// Forgets the history of [key].
  void reset(String key) => _events.remove(key);

  void _sweepIfNeeded(DateTime now) {
    _writesSinceSweep++;
    if (_writesSinceSweep < 256) return;
    _writesSinceSweep = 0;
    _events.removeWhere((_, events) {
      events.removeWhere((at) => now.difference(at) >= window);
      return events.isEmpty;
    });
  }
}

/// Formats a wait duration as a short, human-friendly phrase.
String describeWait(Duration wait) {
  final seconds = wait.inSeconds.clamp(1, 24 * 60 * 60);
  if (seconds < 60) return '$seconds second${seconds == 1 ? '' : 's'}';
  final minutes = (seconds / 60).ceil();
  return '$minutes minute${minutes == 1 ? '' : 's'}';
}
