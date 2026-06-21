import 'package:consultation_medicale/providers/app_provider.dart';
import 'package:consultation_medicale/screens/medecin/patient_detail_screen.dart';
import 'package:consultation_medicale/widgets/gradient_header.dart';
import 'package:consultation_medicale/widgets/patient_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PatientsScreen extends StatelessWidget {
  const PatientsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: GradientHeader(
            title: 'Mes patients',
            subtitle: '${app.patients.length} dossiers actifs',
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              onChanged: app.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'Rechercher un patient, une pathologie…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: app.searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => app.setSearchQuery(''),
                      )
                    : null,
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: app.patients.isEmpty
              ? const SliverToBoxAdapter(
                  child: Center(child: Text('Aucun patient trouvé')),
                )
              : SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final patient = app.patients[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: PatientCard(
                          patient: patient,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PatientDetailScreen(patient: patient),
                            ),
                          ),
                        ),
                      );
                    },
                    childCount: app.patients.length,
                  ),
                ),
        ),
      ],
    );
  }
}
