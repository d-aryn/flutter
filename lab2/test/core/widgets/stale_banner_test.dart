import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/widgets/stale_banner.dart';

void main() {
  test('the age of the cache in words', () {
    expect(StaleBanner.age(const Duration(seconds: 20)), 'just now');
    expect(StaleBanner.age(const Duration(minutes: 5)), '5 min ago');
    expect(StaleBanner.age(const Duration(hours: 2, minutes: 10)), '2 h ago');
    expect(StaleBanner.age(const Duration(days: 3)), '3 d ago');
  });
}
