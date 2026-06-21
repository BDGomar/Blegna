import 'package:consultation_medicale/models/consultation.dart';
import 'package:consultation_medicale/models/patient.dart';
import 'package:consultation_medicale/models/rendez_vous.dart';
import 'package:consultation_medicale/models/user_role.dart';
import 'package:consultation_medicale/services/auth_service.dart';
import 'package:consultation_medicale/services/fhir_service.dart';
import 'package:consultation_medicale/services/notification_service.dart';
import 'package:consultation_medicale/services/pdf_export_service.dart';
import 'package:consultation_medicale/services/storage_service.dart';
import 'package:consultation_medicale/services/sync_service.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

class AppProvider extends ChangeNotifier {
  AppProvider({
    AuthService? authService,
    StorageService? storageService,
    FhirService? fhirService,
    SyncService? syncService,
    NotificationService? notificationService,
  })  : _auth = authService ?? AuthService(),
        _storage = storageService ?? StorageService(),
        _fhir = fhirService ?? FhirService(),
        _sync = syncService ?? SyncService(storage: storageService),
        _notifications = notificationService ?? NotificationService();

  final AuthService _auth;
  final StorageService _storage;
  final FhirService _fhir;
  final SyncService _sync;
  final NotificationService _notifications;
  final _uuid = const Uuid();

  bool _loading = true;
  bool _needsConsent = false;
  bool _authenticated = false;
  bool _biometricUnlocked = false;
  AppUser? _user;
  FhirResult? _lastFhirResult;
  String? _syncMessage;
  String _searchQuery = '';

  bool get loading => _loading;
  bool get needsConsent => _needsConsent;
  bool get authenticated => _authenticated;
  bool get biometricUnlocked => _biometricUnlocked;
  AppUser? get user => _user;
  FhirResult? get lastFhirResult => _lastFhirResult;
  String? get syncMessage => _syncMessage;
  String get searchQuery => _searchQuery;
  StorageService get storage => _storage;
  NotificationService get notifications => _notifications;
  PdfExportService get pdf => PdfExportService(storage: _storage);

  bool get isMedecin => _user?.role == UserRole.medecin;
  bool get isPatient => _user?.role == UserRole.patient;

  List<Patient> get patients {
    final all = _storage.tousLesPatients();
    if (_searchQuery.isEmpty) return all;
    final q = _searchQuery.toLowerCase();
    return all
        .where((p) =>
            p.nomComplet.toLowerCase().contains(q) ||
            p.pathologies.any((path) => path.toLowerCase().contains(q)))
        .toList();
  }

  List<RendezVous> get rdvMedecin => _storage.tousLesRdv();
  List<RendezVous> get rdvDuJour => _storage.rdvDuJour();
  List<Consultation> get consultations => _storage.toutesLesConsultations();

  List<RendezVous> rdvPatient(String? patientId) =>
      patientId == null ? [] : _storage.rdvPourPatient(patientId);

  Patient? patientConnecte() =>
      _user?.patientId == null ? null : _storage.patientParId(_user!.patientId!);

  Future<void> init() async {
    _loading = true;
    notifyListeners();

    await _storage.init();
    await _notifications.init();

    _needsConsent = await _auth.estPremierLancement();
    final session = await _auth.sessionActive();

    if (session != null) {
      _user = _mapSession(session);
      _authenticated = true;
      _biometricUnlocked = true;
    }

    _lastFhirResult = await _fhir.recupererPatients(count: 3);

    _loading = false;
    notifyListeners();
  }

  AppUser _mapSession(Map<String, dynamic> session) => AppUser(
        id: session['id'] as String,
        nom: session['nom'] as String,
        email: session['email'] as String? ?? '',
        role: UserRole.values.byName(session['role'] as String),
        patientId: session['patientId'] as String?,
        specialite: session['specialite'] as String?,
      );

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> accepterConsentement() async {
    await _auth.enregistrerConsentement();
    _needsConsent = false;
    notifyListeners();
  }

  Future<String?> connexion(String email, String password) async {
    final result = await _auth.connexion(email, password);
    if (result == null) return 'Identifiants incorrects';

    _user = AppUser(
      id: result['id'] as String,
      nom: result['nom'] as String,
      email: email.trim().toLowerCase(),
      role: UserRole.values.byName(result['role'] as String),
      patientId: result['patientId'] as String?,
      specialite: result['specialite'] as String?,
    );
    _authenticated = true;
    _biometricUnlocked = false;
    notifyListeners();
    return null;
  }

  Future<bool> deverrouillerBiometrie() async {
    final ok = await _auth.authentifierBiometrie();
    if (ok) {
      _biometricUnlocked = true;
      notifyListeners();
    }
    return ok;
  }

  Future<void> deconnexion() async {
    await _auth.deconnexion();
    _authenticated = false;
    _biometricUnlocked = false;
    _user = null;
    notifyListeners();
  }

  Future<String?> ajouterRdv({
    required String patientId,
    required String patientNom,
    required DateTime dateHeure,
    required String motif,
  }) async {
    if (motif.trim().length < 3) return 'Motif trop court (min. 3 caractères)';
    if (dateHeure.isBefore(DateTime.now())) {
      return 'La date doit être dans le futur';
    }

    final rdv = RendezVous(
      id: _uuid.v4(),
      patientId: patientId,
      patientNom: patientNom,
      dateHeure: dateHeure,
      motif: motif.trim(),
      statut: StatutRdv.planifie,
    );

    await _storage.ajouterRdv(rdv);
    await _notifications.programmerRappelRdv(rdv);
    notifyListeners();
    return null;
  }

  Future<String?> ajouterConsultation({
    required String patientId,
    required String patientNom,
    required String diagnostic,
    required String notes,
    int? tensionSys,
    int? tensionDia,
    double? poids,
  }) async {
    if (diagnostic.trim().length < 3) return 'Diagnostic obligatoire';
    if (tensionSys != null && (tensionSys < 60 || tensionSys > 250)) {
      return 'Tension systolique invalide';
    }
    if (tensionDia != null && (tensionDia < 40 || tensionDia > 150)) {
      return 'Tension diastolique invalide';
    }

    final gravite = Consultation.evaluerGravite(tensionSys, tensionDia);
    final consultation = Consultation(
      id: _uuid.v4(),
      patientId: patientId,
      patientNom: patientNom,
      date: DateTime.now(),
      diagnostic: diagnostic.trim(),
      notes: notes.trim(),
      tensionSystolique: tensionSys,
      tensionDiastolique: tensionDia,
      poids: poids,
      gravite: gravite,
    );

    await _storage.ajouterConsultation(consultation);

    if (tensionSys != null && tensionDia != null) {
      final patient = _storage.patientParId(patientId);
      if (patient != null) {
        await _storage.sauvegarderPatient(
          patient.copyWith(derniereTension: '$tensionSys/$tensionDia mmHg'),
        );
      }
    }

    final sync = SyncService(storage: _storage);
    if (await sync.estEnLigne()) {
      await _storage.marquerConsultationSync(consultation.id);
    }

    notifyListeners();
    return null;
  }

  Future<void> changerStatutRdv(RendezVous rdv, StatutRdv statut) async {
    await _storage.mettreAJourRdv(rdv.copyWith(statut: statut));
    notifyListeners();
  }

  Future<void> synchroniser() async {
    final result = await _sync.synchroniser();
    _syncMessage = result.message;
    notifyListeners();
  }

  Future<void> refreshFhir() async {
    _lastFhirResult = await _fhir.recupererPatients(count: 5);
    notifyListeners();
  }
}
