import 'package:consultation_medicale/app.dart';
import 'package:consultation_medicale/providers/app_provider.dart';
import 'package:consultation_medicale/screens/medecin/agenda_screen.dart';
import 'package:consultation_medicale/screens/medecin/dashboard_medecin_screen.dart';
import 'package:consultation_medicale/screens/medecin/patients_screen.dart';
import 'package:consultation_medicale/screens/patient/dossier_patient_screen.dart';
import 'package:consultation_medicale/screens/patient/mes_rdv_screen.dart';
import 'package:consultation_medicale/screens/patient/patient_home_screen.dart';
import 'package:consultation_medicale/screens/profil_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    final pages = app.isMedecin
        ? const [
            DashboardMedecinScreen(),
            PatientsScreen(),
            AgendaScreen(),
            ProfilScreen(),
          ]
        : const [
            PatientHomeScreen(),
            MesRdvScreen(),
            DossierPatientScreen(),
            ProfilScreen(),
          ];

    final destinations = app.isMedecin
        ? const [
            NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Accueil'),
            NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'Patients'),
            NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'Agenda'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
          ]
        : const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Accueil'),
            NavigationDestination(icon: Icon(Icons.event_outlined), selectedIcon: Icon(Icons.event), label: 'Mes RDV'),
            NavigationDestination(icon: Icon(Icons.folder_outlined), selectedIcon: Icon(Icons.folder), label: 'Dossier'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
          ];

    return Scaffold(
      backgroundColor: ConsultationApp.surface,
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: destinations,
        indicatorColor: ConsultationApp.primary.withValues(alpha: 0.15),
      ),
    );
  }
}
