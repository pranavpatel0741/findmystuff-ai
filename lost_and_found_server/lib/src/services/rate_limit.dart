/// At most [max] calls per [window] for each key (a person, usually),
/// counted on this server. Enough to stop one account looping on a paid
/// API; replicas count apart, so a scaled-out API allows a little more.
class RateLimit {
  RateLimit(this.max, this.window);

  final int max;
  final Duration window;

  final _calls = <String, List<DateTime>>{};

  /// Whether [key] may make a call now, counting it if so.
  bool allow(String key, {DateTime? now}) {
    now ??= DateTime.now();
    final since = now.subtract(window);
    if (_calls.length > 10000) {
      // Forget the people who haven't called within the window.
      _calls.removeWhere(
        (_, calls) => calls.isEmpty || !calls.last.isAfter(since),
      );
    }
    final calls = (_calls[key] ??= [])..removeWhere((at) => !at.isAfter(since));
    if (calls.length >= max) return false;
    calls.add(now);
    return true;
  }
}
