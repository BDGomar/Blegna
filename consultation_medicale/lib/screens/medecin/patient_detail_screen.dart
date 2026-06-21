import 'package:consultation_medicale/app.dart';
import 'package:consultation_medicale/models/patient.dart';
import 'package:consultation_medicale/providers/app_provider.dart';
import 'package:consultation_medicale/screens/medecin/consultation_form_screen.dart';
import 'package:consultation_medicale/screens/medecin/rdv_form_screen.dart';
import 'package:consultation_medicale/widgets/consultation_card.dart';
import 'package:consultation_medicale/widgets/gradient_header.dart';
import 'package:consultation_medicale/widgets/rdv_card.dart';
import 'package:consultation_medicale/widgets/tension_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PatientDetailScreen extends StatelessWidget {
  const PatientDetailScreen({super.key, required this.patient});

  final Patient patient;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final consultations = app.storage.consultationsPourPatient(patient.id);
    final rdvs = app.storage.rdvPourPatient(patient.id);

    return Scaffold(
      backgroundColor: ConsultationApp.surface,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: GradientHeader(
              title: patient.nomComplet,
              subtitle: '${patient.age} ans · ${patient.groupeSanguin ?? "—"}',
              onBack: () => Navigator.pop(context),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(
                        avatar: CircleAvatar(backgroundColor: patient.couleurPriorite, radius: 6),
                        label: Text(patient.libellePriorite),
                      ),
                      if (patient.derniereTension != null)
                        Chip(
                          avatar: const Icon(Icons.monitor_heart_outlined, size: 16),
                          label: Text(patient.derniereTension!),
                        ),
                      ...patient.pathologies.map((p) => Chip(label: Text(p))),
                    ],
                  ),
                  if (patient.allergies.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.red.shade100),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.warning_amber, color: Colors.red.shade700),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Allergies : ${patient.allergies.join(", ")}',
                              style: TextStyle(color: Colors.red.shade800, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ConsultationFormScreen(patient: patient),
                            ),
                          ),
                          icon: const Icon(Icons.note_add_outlined),
                          label: const Text('Consultation'),
                          style: FilledButton.styleFrom(backgroundColor: ConsultationApp.primary),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RdvFormScreen(patient: patient),
                            ),
                          ),
                          icon: const Icon(Icons.event),
                          label: const Text('RDV'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => app.pdf.exporterDossierPatient(patient),
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: const Text('Exporter le dossier PDF'),
                  ),
                  const SizedBox(height: 24),
                  if (consultations.length >= 2) ...[
                    Text('Évolution tension', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    TensionChart(consultations: consultations),
                    const SizedBox(height: 24),
                  ],
                  Text('Historique consultations', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  ...consultations.map((c) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ConsultationCard(consultation: c),
                      )),
                  const SizedBox(height: 16),
                  Text('Rendez-vous', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  ...rdvs.map((r) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: RdvCard(
                          rdv: r,
                          onStatusChange: (s) => app.changerStatutRdv(r, s),
                        ),
                      )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
