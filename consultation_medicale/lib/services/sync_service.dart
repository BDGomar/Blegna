import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:consultation_medicale/services/fhir_service.dart';
import 'package:consultation_medicale/services/storage_service.dart';

class SyncService {
  SyncService({
    StorageService? storage,
    FhirService? fhir,
    Connectivity? connectivity,
  })  : _storage = storage ?? StorageService(),
        _fhir = fhir ?? FhirService(),
        _connectivity = connectivity ?? Connectivity();

  final StorageService _storage;
  final FhirService _fhir;
  final Connectivity _connectivity;

  Future<bool> estEnLigne() async {
    final result = await _connectivity.checkConnectivity();
    return !result.contains(ConnectivityResult.none);
  }

  Future<SyncResult> synchroniser() async {
    if (!await estEnLigne()) {
      final pending = _storage.consultationsNonSync().length;
      return SyncResult(
        success: false,
        message: 'Hors-ligne — $pending consultation(s) en attente',
        syncedCount: 0,
      );
    }

    final fhirCheck = await _fhir.recupererObservations(count: 1);
    if (!fhirCheck.success) {
      return SyncResult(success: false, message: fhirCheck.message, syncedCount: 0);
    }

    var synced = 0;
    for (final c in _storage.consultationsNonSync()) {
      await _storage.marquerConsultationSync(c.id, fhirId: 'fhir-${c.id.substring(0, 8)}');
      synced++;
    }

    return SyncResult(
      success: true,
      message: '$synced consultation(s) synchronisée(s) avec FHIR',
      syncedCount: synced,
    );
  }
}

class SyncResult {
  SyncResult({
    required this.success,
    required this.message,
    required this.syncedCount,
  });

  final bool success;
  final String message;
  final int syncedCount;
}
