import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Versioned deterministic PRNG implementing SplitMix64 with 64-bit unsigned
/// arithmetic via [BigInt] for exact cross-platform reproducibility.
class SplitMix64 {
  static final BigInt _mask64 = (BigInt.one << 64) - BigInt.one;
  static final BigInt _gamma = BigInt.parse('9E3779B97F4A7C15', radix: 16);
  static final BigInt _mul1 = BigInt.parse('BF58476D1CE4E5B9', radix: 16);
  static final BigInt _mul2 = BigInt.parse('94D049BB133111EB', radix: 16);

  final String generatorVersion;
  BigInt _state;

  SplitMix64(int seed, {this.generatorVersion = '1.0.0'})
    : _state = BigInt.from(seed) & _mask64;

  /// Derives a deterministic 64-bit seed from `sha256("$utcPeriod|$packVersion|$mode")`.
  static int derivePeriodSeed({
    required String utcPeriod,
    required String packVersion,
    required String mode,
  }) {
    final digest = sha256.convert(utf8.encode('$utcPeriod|$packVersion|$mode'));
    final bytes = Uint8List.fromList(digest.bytes.sublist(0, 8));
    final data = ByteData.sublistView(bytes);
    return data.getInt64(0, Endian.big);
  }

  /// Advances state and returns the next unsigned 64-bit integer as [BigInt].
  BigInt nextUint64() {
    _state = (_state + _gamma) & _mask64;
    var z = _state;
    z = ((z ^ (z >> 30)) * _mul1) & _mask64;
    z = ((z ^ (z >> 27)) * _mul2) & _mask64;
    return (z ^ (z >> 31)) & _mask64;
  }

  /// Returns a deterministic integer in `[0, max)`.
  int nextInt(int max) {
    if (max <= 0) {
      throw ArgumentError.value(max, 'max', 'Must be positive');
    }
    return (nextUint64() % BigInt.from(max)).toInt();
  }

  /// Returns a deterministic double in `[0.0, 1.0)`.
  double nextDouble() {
    final upper53 = (nextUint64() >> 11).toInt();
    return upper53 / 9007199254740992.0; // 2^53
  }

  /// Returns a deterministically shuffled copy of [items] (Fisher-Yates).
  List<T> shuffled<T>(Iterable<T> items) {
    final list = List<T>.from(items);
    for (var i = list.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final tmp = list[i];
      list[i] = list[j];
      list[j] = tmp;
    }
    return list;
  }
}
