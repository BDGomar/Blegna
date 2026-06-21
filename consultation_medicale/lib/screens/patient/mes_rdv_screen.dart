import 'package:consultation_medicale/providers/app_provider.dart';
import 'package:consultation_medicale/widgets/gradient_header.dart';
import 'package:consultation_medicale/widgets/rdv_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MesRdvScreen extends StatelessWidget {
  const MesRdvScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final rdvs = app.rdvPatient(app.user?.patientId);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: GradientHeader(
            title: 'Mes rendez-vous',
            subtitle: '${rdvs.length} rendez-vous enregistrés',
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: rdvs.isEmpty
              ? const SliverToBoxAdapter(child: Center(child: Text('Aucun rendez-vous')))
              : SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: RdvCard(rdv: rdvs[index]),
                    ),
                    childCount: rdvs.length,
                  ),
                ),
        ),
      ],
    );
  }
}
