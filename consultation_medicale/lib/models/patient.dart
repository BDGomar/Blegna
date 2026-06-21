import 'package:flutter/material.dart';

enum PrioritePatient { stable, surveillance, urgent }

class Patient {
  Patient({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.dateNaissance,
    this.telephone,
    this.groupeSanguin,
    this.pathologies = const [],
    this.allergies = const [],
    this.derniereTension,
    this.notes = '',
  });

  final String id;
  final String nom;
  final String prenom;
  final DateTime dateNaissance;
  final String? telephone;
  final String? groupeSanguin;
  final List<String> pathologies;
  final List<String> allergies;
  final String? derniereTension;
  final String notes;

  String get nomComplet => '$prenom $nom';

  int get age {
    final now = DateTime.now();
    var years = now.year - dateNaissance.year;
    if (now.month < dateNaissance.month ||
        (now.month == dateNaissance.month && now.day < dateNaissance.day)) {
      years--;
    }
    return years;
  }

  PrioritePatient get priorite {
    if (pathologies.any((p) => p.contains('Insuffisance') || p.contains('Diabète type 1'))) {
      return PrioritePatient.urgent;
    }
    if (pathologies.isNotEmpty) return PrioritePatient.surveillance;
    return PrioritePatient.stable;
  }

  Color get couleurPriorite => switch (priorite) {
        PrioritePatient.urgent => const Color(0xFFEF4444),
        PrioritePatient.surveillance => const Color(0xFFF97316),
        PrioritePatient.stable => const Color(0xFF10B981),
      };

  String get libellePriorite => switch (priorite) {
        PrioritePatient.urgent => 'Urgent',
        PrioritePatient.surveillance => 'Surveillance',
        PrioritePatient.stable => 'Stable',
      };

  Map<String, dynamic> toMap() => {
        'id': id,
        'nom': nom,
        'prenom': prenom,
        'dateNaissance': dateNaissance.toIso8601String(),
        'telephone': telephone,
        'groupeSanguin': groupeSanguin,
        'pathologies': pathologies,
        'allergies': allergies,
        'derniereTension': derniereTension,
        'notes': notes,
      };

  factory Patient.fromMap(Map<dynamic, dynamic> map) => Patient(
        id: map['id'] as String,
        nom: map['nom'] as String,
        prenom: map['prenom'] as String,
        dateNaissance: DateTime.parse(map['dateNaissance'] as String),
        telephone: map['telephone'] as String?,
        groupeSanguin: map['groupeSanguin'] as String?,
        pathologies: List<String>.from(map['pathologies'] as List? ?? []),
        allergies: List<String>.from(map['allergies'] as List? ?? []),
        derniereTension: map['derniereTension'] as String?,
        notes: map['notes'] as String? ?? '',
      );

  Patient copyWith({
    String? notes,
    String? derniereTension,
    List<String>? pathologies,
  }) =>
      Patient(
        id: id,
        nom: nom,
        prenom: prenom,
        dateNaissance: dateNaissance,
        telephone: telephone,
        groupeSanguin: groupeSanguin,
        pathologies: pathologies ?? this.pathologies,
        allergies: allergies,
        derniereTension: derniereTension ?? this.derniereTension,
        notes: notes ?? this.notes,
      );
}
