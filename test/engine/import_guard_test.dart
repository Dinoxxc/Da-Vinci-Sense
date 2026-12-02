import 'dart:io';

import 'package:test/test.dart';

void main() {
  test(
    'lib/engine/ must remain 100% Pure Dart (zero Flutter/UI/Drift imports)',
    () {
      final engineDir = Directory('lib/engine');
      expect(engineDir.existsSync(), isTrue);

      final forbidden = <String>[
        'package:flutter/',
        'dart:ui',
        'package:drift/',
        'package:shared_preferences/',
        'package:google_mobile_ads/',
      ];

      final dartFiles = engineDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'));

      expect(dartFiles.isNotEmpty, isTrue);

      for (final file in dartFiles) {
        final content = file.readAsStringSync();
        for (final pattern in forbidden) {
          expect(
            content.contains(pattern),
            isFalse,
            reason: '${file.path} contains forbidden import "$pattern"',
          );
        }
      }
    },
  );
}
