import 'package:flutter/material.dart';

enum StatutRdv {
  planifie('Planifié', Color(0xFF3B82F6)),
  confirme('Confirmé', Color(0xFF10B981)),
  enCours('En cours', Color(0xFF8B5CF6)),
  termine('Terminé', Color(0xFF64748B)),
  annule('Annulé', Color(0xFFEF4444));

  const StatutRdv(this.label, this.couleur);
  final String label;
  final Color couleur;
}

class RendezVous {
  RendezVous({
    required this.id,
    required this.patientId,
    required this.patientNom,
    required this.dateHeure,
    required this.motif,
    this.statut = StatutRdv.planifie,
    this.lieu = 'Cabinet — CHU Yalgado',
    this.estSynchronise = false,
    this.rappelProgramme = false,
  });

  final String id;
  final String patientId;
  final String patientNom;
  final DateTime dateHeure;
  final String motif;
  final StatutRdv statut;
  final String lieu;
  final bool estSynchronise;
  final bool rappelProgramme;

  bool get estAujourdhui {
    final now = DateTime.now();
    return dateHeure.year == now.year &&
        dateHeure.month == now.month &&
        dateHeure.day == now.day;
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'patientId': patientId,
        'patientNom': patientNom,
        'dateHeure': dateHeure.toIso8601String(),
        'motif': motif,
        'statut': statut.name,
        'lieu': lieu,
        'estSynchronise': estSynchronise,
        'rappelProgramme': rappelProgramme,
      };

  factory RendezVous.fromMap(Map<dynamic, dynamic> map) => RendezVous(
        id: map['id'] as String,
        patientId: map['patientId'] as String,
        patientNom: map['patientNom'] as String,
        dateHeure: DateTime.parse(map['dateHeure'] as String),
        motif: map['motif'] as String,
        statut: StatutRdv.values.byName(map['statut'] as String),
        lieu: map['lieu'] as String? ?? 'Cabinet',
        estSynchronise: map['estSynchronise'] as bool? ?? false,
        rappelProgramme: map['rappelProgramme'] as bool? ?? false,
      );

  RendezVous copyWith({
    StatutRdv? statut,
    bool? estSynchronise,
    bool? rappelProgramme,
  }) =>
      RendezVous(
        id: id,
        patientId: patientId,
        patientNom: patientNom,
        dateHeure: dateHeure,
        motif: motif,
        statut: statut ?? this.statut,
        lieu: lieu,
        estSynchronise: estSynchronise ?? this.estSynchronise,
        rappelProgramme: rappelProgramme ?? this.rappelProgramme,
      );
}
