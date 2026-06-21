import 'dart:convert';

import 'package:http/http.dart' as http;

class FhirService {
  FhirService({this.baseUrl = 'https://hapi.fhir.org/baseR4'});

  final String baseUrl;

  Future<FhirResult> recupererPatients({int count = 5}) async {
    try {
      final uri = Uri.parse('$baseUrl/Patient').replace(queryParameters: {
        '_count': '$count',
        '_sort': '-_lastUpdated',
      });

      final response = await http
          .get(uri, headers: {'Accept': 'application/fhir+json'})
          .timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) {
        return FhirResult.echec('Serveur FHIR indisponible (${response.statusCode})');
      }

      final bundle = jsonDecode(response.body) as Map<String, dynamic>;
      final entries = bundle['entry'] as List<dynamic>? ?? [];

      final patients = entries.map((entry) {
        final resource = entry['resource'] as Map<String, dynamic>;
        final name = (resource['name'] as List?)?.first as Map<String, dynamic>?;
        final family = name?['family'] as String? ?? 'Inconnu';
        final given = (name?['given'] as List?)?.first as String? ?? '';
        final gender = resource['gender'] as String? ?? 'unknown';
        final birth = resource['birthDate'] as String?;

        return FhirPatientRef(
          id: resource['id'] as String? ?? '',
          nom: '$given $family'.trim(),
          genre: gender,
          dateNaissance: birth,
        );
      }).toList();

      return FhirResult.succes(
        '${patients.length} patient(s) récupéré(s) depuis FHIR',
        patients,
      );
    } catch (e) {
      return FhirResult.echec('Erreur connexion FHIR: $e');
    }
  }

  Future<FhirResult> recupererObservations({int count = 5}) async {
    try {
      final uri = Uri.parse('$baseUrl/Observation').replace(queryParameters: {
        'code': '85354-9',
        '_count': '$count',
        '_sort': '-date',
      });

      final response = await http
          .get(uri, headers: {'Accept': 'application/fhir+json'})
          .timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) {
        return FhirResult.echec('Observations FHIR indisponibles');
      }

      final bundle = jsonDecode(response.body) as Map<String, dynamic>;
      final countEntries = (bundle['entry'] as List?)?.length ?? 0;

      return FhirResult.succes(
        '$countEntries observation(s) vitales récupérées (GET FHIR)',
        [],
      );
    } catch (_) {
      return FhirResult.echec('Mode hors-ligne — FHIR inaccessible');
    }
  }
}

class FhirPatientRef {
  FhirPatientRef({
    required this.id,
    required this.nom,
    required this.genre,
    this.dateNaissance,
  });

  final String id;
  final String nom;
  final String genre;
  final String? dateNaissance;
}

class FhirResult {
  FhirResult._({
    required this.success,
    required this.message,
    this.patients = const [],
  });

  final bool success;
  final String message;
  final List<FhirPatientRef> patients;

  factory FhirResult.succes(String message, List<FhirPatientRef> patients) =>
      FhirResult._(success: true, message: message, patients: patients);

  factory FhirResult.echec(String message) =>
      FhirResult._(success: false, message: message);
}
