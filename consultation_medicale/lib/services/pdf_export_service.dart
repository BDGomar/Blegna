import 'package:consultation_medicale/models/consultation.dart';
import 'package:consultation_medicale/models/patient.dart';
import 'package:consultation_medicale/services/storage_service.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfExportService {
  PdfExportService({StorageService? storage})
      : _storage = storage ?? StorageService();

  final StorageService _storage;
  final _dateFormat = DateFormat('dd/MM/yyyy HH:mm');

  Future<void> exporterDossierPatient(Patient patient) async {
    final consultations = _storage.consultationsPourPatient(patient.id);
    final rdvs = _storage.rdvPourPatient(patient.id);

    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              'Dossier médical — ${patient.nomComplet}',
              style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Text('Âge : ${patient.age} ans · Groupe : ${patient.groupeSanguin ?? "—"}'),
          pw.Text('Téléphone : ${patient.telephone ?? "—"}'),
          pw.Text('Pathologies : ${patient.pathologies.join(", ").isEmpty ? "Aucune" : patient.pathologies.join(", ")}'),
          pw.Text('Allergies : ${patient.allergies.join(", ").isEmpty ? "Aucune" : patient.allergies.join(", ")}'),
          pw.Divider(),
          pw.Header(level: 1, text: 'Consultations (${consultations.length})'),
          ...consultations.map((c) => _consultationBlock(c)),
          pw.Divider(),
          pw.Header(level: 1, text: 'Rendez-vous (${rdvs.length})'),
          ...rdvs.map(
            (r) => pw.Bullet(
              text:
                  '${_dateFormat.format(r.dateHeure)} — ${r.motif} [${r.statut.label}]',
            ),
          ),
          pw.Spacer(),
          pw.Text(
            'Document généré le ${_dateFormat.format(DateTime.now())} — Données chiffrées localement',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => doc.save());
  }

  pw.Widget _consultationBlock(Consultation c) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(height: 8),
          pw.Text(
            _dateFormat.format(c.date),
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.Text('Diagnostic : ${c.diagnostic}'),
          if (c.tensionFormatted != null) pw.Text('Tension : ${c.tensionFormatted}'),
          if (c.poids != null) pw.Text('Poids : ${c.poids} kg'),
          pw.Text('Notes : ${c.notes}'),
          pw.Text('Gravité : ${c.gravite.label}'),
        ],
      );
}
