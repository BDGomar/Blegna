import 'package:consultation_medicale/models/consultation.dart';
import 'package:consultation_medicale/models/patient.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Consultation', () {
    test('gravite normale pour tension normale', () {
      expect(
        Consultation.evaluerGravite(120, 80),
        GraviteConsultation.normale,
      );
    });

    test('gravite moderee pour hypertension grade 1', () {
      expect(
        Consultation.evaluerGravite(145, 92),
        GraviteConsultation.moderee,
      );
    });

    test('gravite severe pour crise hypertensive', () {
      expect(
        Consultation.evaluerGravite(185, 110),
        GraviteConsultation.severe,
      );
    });
  });

  group('Patient', () {
    test('priorite urgente pour pathologie critique', () {
      final patient = Patient(
        id: '1',
        nom: 'Test',
        prenom: 'User',
        dateNaissance: DateTime(1980, 1, 1),
        pathologies: ['Insuffisance rénale chronique'],
      );
      expect(patient.priorite, PrioritePatient.urgent);
    });

    test('priorite stable sans pathologie', () {
      final patient = Patient(
        id: '2',
        nom: 'Test',
        prenom: 'Sain',
        dateNaissance: DateTime(1990, 1, 1),
      );
      expect(patient.priorite, PrioritePatient.stable);
    });
  });
}
