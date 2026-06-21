import 'package:flutter/material.dart';

enum GraviteConsultation {
  normale('Normale', Color(0xFF10B981)),
  moderee('Modérée', Color(0xFFF97316)),
  severe('Sévère', Color(0xFFEF4444));

  const GraviteConsultation(this.label, this.couleur);
  final String label;
  final Color couleur;
}

class Consultation {
  Consultation({
    required this.id,
    required this.patientId,
    required this.patientNom,
    required this.date,
    required this.diagnostic,
    required this.notes,
    this.tensionSystolique,
    this.tensionDiastolique,
    this.poids,
    this.gravite = GraviteConsultation.normale,
    this.estSynchronisee = false,
    this.fhirId,
  });

  final String id;
  final String patientId;
  final String patientNom;
  final DateTime date;
  final String diagnostic;
  final String notes;
  final int? tensionSystolique;
  final int? tensionDiastolique;
  final double? poids;
  final GraviteConsultation gravite;
  final bool estSynchronisee;
  final String? fhirId;

  String? get tensionFormatted {
    if (tensionSystolique == null || tensionDiastolique == null) return null;
    return '$tensionSystolique/$tensionDiastolique mmHg';
  }

  static GraviteConsultation evaluerGravite(int? sys, int? dia) {
    if (sys == null || dia == null) return GraviteConsultation.normale;
    if (sys >= 180 || dia >= 120 || sys < 90) return GraviteConsultation.severe;
    if (sys >= 140 || dia >= 90) return GraviteConsultation.moderee;
    return GraviteConsultation.normale;
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'patientId': patientId,
        'patientNom': patientNom,
        'date': date.toIso8601String(),
        'diagnostic': diagnostic,
        'notes': notes,
        'tensionSystolique': tensionSystolique,
        'tensionDiastolique': tensionDiastolique,
        'poids': poids,
        'gravite': gravite.name,
        'estSynchronisee': estSynchronisee,
        'fhirId': fhirId,
      };

  factory Consultation.fromMap(Map<dynamic, dynamic> map) => Consultation(
        id: map['id'] as String,
        patientId: map['patientId'] as String,
        patientNom: map['patientNom'] as String,
        date: DateTime.parse(map['date'] as String),
        diagnostic: map['diagnostic'] as String,
        notes: map['notes'] as String,
        tensionSystolique: map['tensionSystolique'] as int?,
        tensionDiastolique: map['tensionDiastolique'] as int?,
        poids: (map['poids'] as num?)?.toDouble(),
        gravite: GraviteConsultation.values.byName(
          map['gravite'] as String? ?? 'normale',
        ),
        estSynchronisee: map['estSynchronisee'] as bool? ?? false,
        fhirId: map['fhirId'] as String?,
      );
}
