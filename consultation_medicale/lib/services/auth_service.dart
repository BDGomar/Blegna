import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class AuthService {
  AuthService({
    LocalAuthentication? auth,
    FlutterSecureStorage? storage,
  })  : _auth = auth ?? LocalAuthentication(),
        _storage = storage ?? const FlutterSecureStorage();

  final LocalAuthentication _auth;
  final FlutterSecureStorage _storage;

  static const demoUsers = {
    'dr.ouedraogo@esante.bf': {
      'password': 'password',
      'role': 'medecin',
      'nom': 'Dr Ouédraogo',
      'id': 'med-001',
      'specialite': 'Médecine générale',
    },
    'mkabore@esante.bf': {
      'password': 'password',
      'role': 'patient',
      'nom': 'Moussa Kaboré',
      'id': 'pat-user-001',
      'patientId': 'pat-001',
    },
    'aminata@esante.bf': {
      'password': 'password',
      'role': 'patient',
      'nom': 'Aminata Konaté',
      'id': 'pat-user-002',
      'patientId': 'pat-002',
    },
  };

  Future<bool> estPremierLancement() async {
    final consent = await _storage.read(key: 'consentement_rgpd');
    return consent == null;
  }

  Future<void> enregistrerConsentement() async {
    await _storage.write(
      key: 'consentement_rgpd',
      value: DateTime.now().toIso8601String(),
    );
  }

  Future<Map<String, dynamic>?> connexion(String email, String password) async {
    final user = demoUsers[email.trim().toLowerCase()];
    if (user == null || user['password'] != password) return null;

    await _storage.write(key: 'session_user', value: jsonEncode({
      'email': email.trim().toLowerCase(),
      'id': user['id'],
      'nom': user['nom'],
      'role': user['role'],
      'patientId': user['patientId'],
      'specialite': user['specialite'],
    }));

    return Map<String, dynamic>.from(user);
  }

  Future<Map<String, dynamic>?> sessionActive() async {
    final raw = await _storage.read(key: 'session_user');
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> deconnexion() async {
    await _storage.delete(key: 'session_user');
  }

  Future<bool> authentifierBiometrie() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final isSupported = await _auth.isDeviceSupported();
      if (!canCheck && !isSupported) return true;

      return await _auth.authenticate(
        localizedReason: 'Identifiez-vous pour accéder aux dossiers médicaux',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }

  Future<String> hashPin(String pin) async {
    final bytes = utf8.encode(pin);
    return sha256.convert(bytes).toString();
  }

  Future<void> enregistrerPin(String pin) async {
    await _storage.write(key: 'biometric_pin_hash', value: await hashPin(pin));
  }

  Future<bool> verifierPin(String pin) async {
    final stored = await _storage.read(key: 'biometric_pin_hash');
    if (stored == null) return true;
    return stored == await hashPin(pin);
  }

  Future<bool> aPinConfigure() async {
    return await _storage.read(key: 'biometric_pin_hash') != null;
  }
}
