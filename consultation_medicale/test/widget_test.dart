import 'package:consultation_medicale/models/consultation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('evaluerGravite retourne une gravite valide', () {
    expect(Consultation.evaluerGravite(120, 80), isNotNull);
  });
}
