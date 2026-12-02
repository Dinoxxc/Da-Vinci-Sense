import 'package:da_vinci_sense/engine/sense_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('SenseEngine facade instantiates cleanly', () {
    const engine = SenseEngine();
    expect(engine.progressionRules.eligibleCodicesInAct(0), equals(3));
  });
}
