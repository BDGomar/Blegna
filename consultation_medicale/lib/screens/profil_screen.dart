import 'package:consultation_medicale/app.dart';
import 'package:consultation_medicale/providers/app_provider.dart';
import 'package:consultation_medicale/widgets/gradient_header.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final user = app.user;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: GradientHeader(
            title: 'Profil',
            subtitle: user?.role.label ?? '',
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              CircleAvatar(
                radius: 40,
                backgroundColor: ConsultationApp.primary.withValues(alpha: 0.15),
                child: Text(
                  (user?.nom.isNotEmpty ?? false) ? user!.nom[0] : '?',
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: ConsultationApp.primary),
                ),
              ),
              const SizedBox(height: 12),
              Text(user?.nom ?? '', style: Theme.of(context).textTheme.titleLarge),
              Text(user?.email ?? '', style: TextStyle(color: Colors.grey.shade600)),
              if (user?.specialite != null) Text(user!.specialite!),
              const SizedBox(height: 24),
              _securityTile(Icons.fingerprint, 'Biométrie', 'Activée'),
              _securityTile(Icons.lock, 'Données chiffrées', 'Hive AES'),
              _securityTile(Icons.verified_user, 'RGPD', 'Consentement enregistré'),
              _securityTile(Icons.cloud_sync, 'FHIR', app.lastFhirResult?.success == true ? 'Connecté' : 'Hors ligne'),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () async {
                  await app.synchroniser();
                  if (context.mounted && app.syncMessage != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(app.syncMessage!)),
                    );
                  }
                },
                icon: const Icon(Icons.sync),
                label: const Text('Synchroniser les données'),
                style: FilledButton.styleFrom(backgroundColor: ConsultationApp.primary),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  await app.deconnexion();
                },
                icon: const Icon(Icons.logout, color: Colors.red),
                label: const Text('Se déconnecter', style: TextStyle(color: Colors.red)),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _securityTile(IconData icon, String title, String value) => Card(
        child: ListTile(
          leading: Icon(icon, color: ConsultationApp.primary),
          title: Text(title),
          trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.w600, color: ConsultationApp.primary)),
        ),
      );
}
