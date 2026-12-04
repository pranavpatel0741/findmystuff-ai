import 'package:lost_and_found_server/src/services/rate_limit.dart';
import 'package:test/test.dart';

void main() {
  final start = DateTime.utc(2026, 11, 30, 12);

  test('allows up to the limit in a window, then refuses', () {
    final limit = RateLimit(3, const Duration(minutes: 1));
    for (var i = 0; i < 3; i++) {
      expect(limit.allow('alex', now: start), isTrue);
    }
    expect(limit.allow('alex', now: start), isFalse);
  });

  test('each person has their own count', () {
    final limit = RateLimit(1, const Duration(minutes: 1));
    expect(limit.allow('alex', now: start), isTrue);
    expect(limit.allow('priya', now: start), isTrue);
    expect(limit.allow('alex', now: start), isFalse);
  });

  test('calls older than the window no longer count', () {
    final limit = RateLimit(2, const Duration(minutes: 1));
    expect(limit.allow('alex', now: start), isTrue);
    expect(limit.allow('alex', now: start), isTrue);
    expect(
      limit.allow('alex', now: start.add(const Duration(seconds: 30))),
      isFalse,
    );
    expect(
      limit.allow(
        'alex',
        now: start.add(const Duration(minutes: 1, seconds: 1)),
      ),
      isTrue,
    );
  });
}
