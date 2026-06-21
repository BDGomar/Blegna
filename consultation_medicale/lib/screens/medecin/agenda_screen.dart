import 'package:consultation_medicale/app.dart';
import 'package:consultation_medicale/models/rendez_vous.dart';
import 'package:consultation_medicale/providers/app_provider.dart';
import 'package:consultation_medicale/screens/medecin/rdv_form_screen.dart';
import 'package:consultation_medicale/widgets/gradient_header.dart';
import 'package:consultation_medicale/widgets/rdv_card.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class AgendaScreen extends StatefulWidget {
  const AgendaScreen({super.key});

  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  StatutRdv? _filtre;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    var rdvs = app.rdvMedecin;
    if (_filtre != null) {
      rdvs = rdvs.where((r) => r.statut == _filtre).toList();
    }

    final grouped = <String, List<RendezVous>>{};
    for (final r in rdvs) {
      final key = DateFormat('EEEE d MMMM', 'fr_FR').format(r.dateHeure);
      grouped.putIfAbsent(key, () => []).add(r);
    }

    return Scaffold(
      backgroundColor: ConsultationApp.surface,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final patients = app.patients;
          if (patients.isEmpty) return;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RdvFormScreen(patient: patients.first),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Nouveau RDV'),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: GradientHeader(
              title: 'Agenda',
              subtitle: '${app.rdvMedecin.length} rendez-vous planifiés',
            ),
          ),
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('Tous'),
                    selected: _filtre == null,
                    onSelected: (_) => setState(() => _filtre = null),
                  ),
                  const SizedBox(width: 8),
                  ...StatutRdv.values.map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(s.label),
                        selected: _filtre == s,
                        onSelected: (_) => setState(() => _filtre = s),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final entry = grouped.entries.elementAt(index);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          entry.key,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                      ...entry.value.map(
                        (r) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: RdvCard(
                            rdv: r,
                            onStatusChange: (s) => app.changerStatutRdv(r, s),
                          ),
                        ),
                      ),
                    ],
                  );
                },
                childCount: grouped.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
