import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:consultation_medicale/models/consultation.dart';
import 'package:consultation_medicale/models/patient.dart';
import 'package:consultation_medicale/models/rendez_vous.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  StorageService({FlutterSecureStorage? storage})
      : _secureStorage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _secureStorage;
  final _uuid = const Uuid();

  Box<Map>? _patientsBox;
  Box<Map>? _rdvBox;
  Box<Map>? _consultationsBox;
  Box? _metaBox;

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    await Hive.initFlutter();
    final key = await _getOrCreateEncryptionKey();

    _patientsBox = await Hive.openBox<Map>(
      'patients_secure',
      encryptionCipher: HiveAesCipher(key),
    );
    _rdvBox = await Hive.openBox<Map>(
      'rdv_secure',
      encryptionCipher: HiveAesCipher(key),
    );
    _consultationsBox = await Hive.openBox<Map>(
      'consultations_secure',
      encryptionCipher: HiveAesCipher(key),
    );
    _metaBox = await Hive.openBox('meta');

    if (_metaBox!.get('seeded') != true) {
      await _seedDemoData();
      await _metaBox!.put('seeded', true);
    }

    _initialized = true;
  }

  Future<Uint8List> _getOrCreateEncryptionKey() async {
    const keyName = 'hive_aes_key';
    final existing = await _secureStorage.read(key: keyName);
    if (existing != null) {
      return base64Decode(existing);
    }

    final random = Random.secure();
    final key = Uint8List.fromList(List.generate(32, (_) => random.nextInt(256)));
    await _secureStorage.write(key: keyName, value: base64Encode(key));
    return key;
  }

  Future<void> _seedDemoData() async {
    final patients = [
      Patient(
        id: 'pat-001',
        nom: 'Kaboré',
        prenom: 'Moussa',
        dateNaissance: DateTime(1968, 5, 12),
        telephone: '+226 70 12 34 56',
        groupeSanguin: 'O+',
        pathologies: ['Hypertension', 'Diabète type 2'],
        allergies: ['Pénicilline'],
        derniereTension: '145/92 mmHg',
      ),
      Patient(
        id: 'pat-002',
        nom: 'Konaté',
        prenom: 'Aminata',
        dateNaissance: DateTime(1990, 3, 15),
        telephone: '+226 76 98 76 54',
        groupeSanguin: 'A+',
        pathologies: ['Asthme léger'],
        allergies: [],
        derniereTension: '118/76 mmHg',
      ),
      Patient(
        id: 'pat-003',
        nom: 'Traoré',
        prenom: 'Ibrahim',
        dateNaissance: DateTime(1959, 11, 3),
        telephone: '+226 78 11 22 33',
        groupeSanguin: 'B+',
        pathologies: ['Insuffisance rénale chronique'],
        allergies: ['Iode'],
        derniereTension: '160/98 mmHg',
      ),
      Patient(
        id: 'pat-004',
        nom: 'Sawadogo',
        prenom: 'Fatimata',
        dateNaissance: DateTime(1985, 7, 22),
        telephone: '+226 71 55 44 33',
        groupeSanguin: 'AB+',
        pathologies: [],
        allergies: [],
        derniereTension: '112/70 mmHg',
      ),
    ];

    for (final p in patients) {
      await _patientsBox!.put(p.id, p.toMap());
    }

    final now = DateTime.now();
    final rdvs = [
      RendezVous(
        id: _uuid.v4(),
        patientId: 'pat-001',
        patientNom: 'Moussa Kaboré',
        dateHeure: DateTime(now.year, now.month, now.day, 9, 0),
        motif: 'Suivi tension artérielle',
        statut: StatutRdv.confirme,
      ),
      RendezVous(
        id: _uuid.v4(),
        patientId: 'pat-002',
        patientNom: 'Aminata Konaté',
        dateHeure: DateTime(now.year, now.month, now.day, 10, 30),
        motif: 'Consultation générale',
        statut: StatutRdv.planifie,
      ),
      RendezVous(
        id: _uuid.v4(),
        patientId: 'pat-003',
        patientNom: 'Ibrahim Traoré',
        dateHeure: DateTime(now.year, now.month, now.day, 14, 0),
        motif: 'Bilan rénal',
        statut: StatutRdv.confirme,
      ),
      RendezVous(
        id: _uuid.v4(),
        patientId: 'pat-001',
        patientNom: 'Moussa Kaboré',
        dateHeure: now.add(const Duration(days: 3)),
        motif: 'Contrôle glycémie',
        statut: StatutRdv.planifie,
      ),
    ];

    for (final r in rdvs) {
      await _rdvBox!.put(r.id, r.toMap());
    }

    final consultations = [
      Consultation(
        id: _uuid.v4(),
        patientId: 'pat-001',
        patientNom: 'Moussa Kaboré',
        date: now.subtract(const Duration(days: 7)),
        diagnostic: 'Hypertension artérielle grade 1',
        notes: 'Adaptation du traitement. Régime hyposodé recommandé.',
        tensionSystolique: 145,
        tensionDiastolique: 92,
        poids: 82.5,
        gravite: GraviteConsultation.moderee,
      ),
      Consultation(
        id: _uuid.v4(),
        patientId: 'pat-001',
        patientNom: 'Moussa Kaboré',
        date: now.subtract(const Duration(days: 21)),
        diagnostic: 'Contrôle diabète type 2',
        notes: 'HbA1c stable. Poursuite Metformine 850mg.',
        tensionSystolique: 138,
        tensionDiastolique: 88,
        poids: 83.0,
      ),
      Consultation(
        id: _uuid.v4(),
        patientId: 'pat-003',
        patientNom: 'Ibrahim Traoré',
        date: now.subtract(const Duration(days: 5)),
        diagnostic: 'IRC stade 3 — surveillance',
        notes: 'Créatinine en légère hausse. Bilan complémentaire prescrit.',
        tensionSystolique: 160,
        tensionDiastolique: 98,
        poids: 74.0,
        gravite: GraviteConsultation.severe,
      ),
    ];

    for (final c in consultations) {
      await _consultationsBox!.put(c.id, c.toMap());
    }
  }

  List<Patient> tousLesPatients() =>
      _patientsBox!.values.map((m) => Patient.fromMap(m)).toList()
        ..sort((a, b) => a.nom.compareTo(b.nom));

  Patient? patientParId(String id) {
    final map = _patientsBox!.get(id);
    return map == null ? null : Patient.fromMap(map);
  }

  Future<void> sauvegarderPatient(Patient patient) async {
    await _patientsBox!.put(patient.id, patient.toMap());
  }

  List<RendezVous> tousLesRdv() =>
      _rdvBox!.values.map((m) => RendezVous.fromMap(m)).toList()
        ..sort((a, b) => a.dateHeure.compareTo(b.dateHeure));

  List<RendezVous> rdvDuJour() =>
      tousLesRdv().where((r) => r.estAujourdhui && r.statut != StatutRdv.annule).toList();

  List<RendezVous> rdvPourPatient(String patientId) =>
      tousLesRdv().where((r) => r.patientId == patientId).toList();

  Future<RendezVous> ajouterRdv(RendezVous rdv) async {
    await _rdvBox!.put(rdv.id, rdv.toMap());
    return rdv;
  }

  Future<void> mettreAJourRdv(RendezVous rdv) async {
    await _rdvBox!.put(rdv.id, rdv.toMap());
  }

  List<Consultation> toutesLesConsultations() =>
      _consultationsBox!.values.map((m) => Consultation.fromMap(m)).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  List<Consultation> consultationsPourPatient(String patientId) =>
      toutesLesConsultations().where((c) => c.patientId == patientId).toList();

  Future<Consultation> ajouterConsultation(Consultation c) async {
    await _consultationsBox!.put(c.id, c.toMap());
    return c;
  }

  Future<void> marquerConsultationSync(String id, {String? fhirId}) async {
    final map = Map<dynamic, dynamic>.from(_consultationsBox!.get(id)!);
    map['estSynchronisee'] = true;
    if (fhirId != null) map['fhirId'] = fhirId;
    await _consultationsBox!.put(id, map);
  }

  Future<void> marquerRdvSync(String id) async {
    final map = Map<dynamic, dynamic>.from(_rdvBox!.get(id)!);
    map['estSynchronise'] = true;
    await _rdvBox!.put(id, map);
  }

  List<Consultation> consultationsNonSync() =>
      toutesLesConsultations().where((c) => !c.estSynchronisee).toList();
}
