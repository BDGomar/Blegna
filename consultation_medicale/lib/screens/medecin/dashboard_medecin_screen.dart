import 'package:consultation_medicale/app.dart';
import 'package:consultation_medicale/providers/app_provider.dart';
import 'package:consultation_medicale/widgets/gradient_header.dart';
import 'package:consultation_medicale/widgets/rdv_card.dart';
import 'package:consultation_medicale/widgets/stat_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DashboardMedecinScreen extends StatelessWidget {
  const DashboardMedecinScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final rdvJour = app.rdvDuJour;
    final patients = app.patients;
    final urgent = patients.where((p) => p.priorite.name == 'urgent').length;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: GradientHeader(
            title: 'Bonjour, ${app.user?.nom ?? "Docteur"}',
            subtitle: app.user?.specialite ?? 'Cabinet médical',
            trailing: IconButton(
              onPressed: () async {
                await app.synchroniser();
                if (context.mounted && app.syncMessage != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(app.syncMessage!)),
                  );
                }
              },
              icon: const Icon(Icons.sync_rounded, color: Colors.white),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Patients',
                      value: '${patients.length}',
                      icon: Icons.people,
                      color: ConsultationApp.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'RDV aujourd\'hui',
                      value: '${rdvJour.length}',
                      icon: Icons.today,
                      color: ConsultationApp.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Urgents',
                      value: '$urgent',
                      icon: Icons.warning_amber_rounded,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Consultations',
                      value: '${app.consultations.length}',
                      icon: Icons.medical_information_outlined,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Patients du jour',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              if (rdvJour.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: Text('Aucun rendez-vous aujourd\'hui')),
                  ),
                )
              else
                ...rdvJour.map((r) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: RdvCard(rdv: r, onTap: () {}),
                    )),
              const SizedBox(height: 16),
              if (app.lastFhirResult != null) ...[
                Text(
                  'Interopérabilité FHIR',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    leading: Icon(
                      app.lastFhirResult!.success ? Icons.cloud_done : Icons.cloud_off,
                      color: app.lastFhirResult!.success ? Colors.green : Colors.orange,
                    ),
                    title: Text(app.lastFhirResult!.message),
                    subtitle: Text(app.lastFhirResult!.success
                        ? '${app.lastFhirResult!.patients.length} référence(s) FHIR'
                        : 'Mode hors-ligne possible'),
                    trailing: IconButton(
                      icon: const Icon(Icons.refresh),
                      onPressed: app.refreshFhir,
                    ),
                  ),
                ),
              ],
            ]),
          ),
        ),
      ],
    );
  }
}
