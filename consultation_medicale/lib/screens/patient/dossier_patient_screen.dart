import 'package:consultation_medicale/providers/app_provider.dart';
import 'package:consultation_medicale/widgets/consultation_card.dart';
import 'package:consultation_medicale/widgets/gradient_header.dart';
import 'package:consultation_medicale/widgets/tension_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DossierPatientScreen extends StatelessWidget {
  const DossierPatientScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final patient = app.patientConnecte();

    if (patient == null) {
      return const Center(child: Text('Dossier non disponible'));
    }

    final consultations = app.storage.consultationsPourPatient(patient.id);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: GradientHeader(
            title: 'Mon dossier médical',
            subtitle: patient.nomComplet,
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _infoRow('Âge', '${patient.age} ans'),
                      _infoRow('Groupe sanguin', patient.groupeSanguin ?? '—'),
                      _infoRow('Téléphone', patient.telephone ?? '—'),
                      _infoRow('Allergies',
                          patient.allergies.isEmpty ? 'Aucune' : patient.allergies.join(', ')),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (consultations.length >= 2) ...[
                TensionChart(consultations: consultations),
                const SizedBox(height: 16),
              ],
              Text('Historique des consultations',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              ...consultations.map(
                (c) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ConsultationCard(consultation: c),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => app.pdf.exporterDossierPatient(patient),
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: const Text('Exporter mon dossier PDF'),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _infoRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(color: Colors.grey.shade600)),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      );
}
