import 'package:da_vinci_sense/engine/sense_engine.dart';
import 'package:test/test.dart';

void main() {
  group('SplitMix64', () {
    test('produces identical sequences for identical seeds', () {
      final a = SplitMix64(14520415);
      final b = SplitMix64(14520415);

      for (var i = 0; i < 50; i++) {
        expect(a.nextUint64(), equals(b.nextUint64()));
      }
    });

    test('produces bounded integers and unit doubles', () {
      final prng = SplitMix64(999);
      for (var i = 0; i < 100; i++) {
        final v = prng.nextInt(12);
        expect(v, greaterThanOrEqualTo(0));
        expect(v, lessThan(12));

        final d = prng.nextDouble();
        expect(d, greaterThanOrEqualTo(0.0));
        expect(d, lessThan(1.0));
      }
    });

    test(
      'derivePeriodSeed is deterministic for UTC period, pack, and mode',
      () {
        final s1 = SplitMix64.derivePeriodSeed(
          utcPeriod: '2026-12-01',
          packVersion: '1.0.0',
          mode: 'daily_mystery',
        );
        final s2 = SplitMix64.derivePeriodSeed(
          utcPeriod: '2026-12-01',
          packVersion: '1.0.0',
          mode: 'daily_mystery',
        );
        final s3 = SplitMix64.derivePeriodSeed(
          utcPeriod: '2026-12-02',
          packVersion: '1.0.0',
          mode: 'daily_mystery',
        );
        expect(s1, equals(s2));
        expect(s1, isNot(equals(s3)));
      },
    );
  });
}
