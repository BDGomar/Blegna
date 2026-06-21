import 'package:consultation_medicale/app.dart';
import 'package:consultation_medicale/providers/app_provider.dart';
import 'package:consultation_medicale/widgets/gradient_header.dart';
import 'package:consultation_medicale/widgets/rdv_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PatientHomeScreen extends StatelessWidget {
  const PatientHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final patient = app.patientConnecte();
    final prochainRdv = app.rdvPatient(app.user?.patientId)
      .where((r) => r.dateHeure.isAfter(DateTime.now()))
      .toList()
      ..sort((a, b) => a.dateHeure.compareTo(b.dateHeure));

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: GradientHeader(
            title: 'Bonjour, ${patient?.prenom ?? app.user?.nom ?? ""}',
            subtitle: 'Votre espace patient sécurisé',
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              if (patient != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Mon état', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        if (patient.derniereTension != null)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.monitor_heart, color: ConsultationApp.primary),
                            title: const Text('Dernière tension'),
                            subtitle: Text(patient.derniereTension!),
                          ),
                        if (patient.pathologies.isNotEmpty)
                          Wrap(
                            spacing: 6,
                            children: patient.pathologies
                                .map((p) => Chip(label: Text(p), visualDensity: VisualDensity.compact))
                                .toList(),
                          ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Text('Prochain rendez-vous', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (prochainRdv.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('Aucun rendez-vous à venir'),
                  ),
                )
              else
                RdvCard(rdv: prochainRdv.first),
            ]),
          ),
        ),
      ],
    );
  }
}
