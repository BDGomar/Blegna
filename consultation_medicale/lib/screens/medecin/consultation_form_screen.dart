import 'package:consultation_medicale/app.dart';
import 'package:consultation_medicale/models/patient.dart';
import 'package:consultation_medicale/providers/app_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ConsultationFormScreen extends StatefulWidget {
  const ConsultationFormScreen({super.key, required this.patient});

  final Patient patient;

  @override
  State<ConsultationFormScreen> createState() => _ConsultationFormScreenState();
}

class _ConsultationFormScreenState extends State<ConsultationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _diagnosticCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _sysCtrl = TextEditingController();
  final _diaCtrl = TextEditingController();
  final _poidsCtrl = TextEditingController();
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle consultation'),
        backgroundColor: ConsultationApp.primary,
        foregroundColor: Colors.white,
      ),
      backgroundColor: ConsultationApp.surface,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: ConsultationApp.primary.withValues(alpha: 0.15),
                    child: Text(widget.patient.prenom[0]),
                  ),
                  title: Text(widget.patient.nomComplet),
                  subtitle: Text('${widget.patient.age} ans'),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _diagnosticCtrl,
                decoration: const InputDecoration(
                  labelText: 'Diagnostic *',
                  hintText: 'Ex: Hypertension artérielle grade 1',
                ),
                validator: (v) =>
                    v == null || v.trim().length < 3 ? 'Minimum 3 caractères' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Notes cliniques',
                  hintText: 'Observations, prescriptions, recommandations…',
                ),
              ),
              const SizedBox(height: 20),
              Text('Constantes vitales', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _sysCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Tension SYS'),
                      validator: (v) {
                        if (v == null || v.isEmpty) return null;
                        final n = int.tryParse(v);
                        if (n == null || n < 60 || n > 250) return '60-250';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _diaCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Tension DIA'),
                      validator: (v) {
                        if (v == null || v.isEmpty) return null;
                        final n = int.tryParse(v);
                        if (n == null || n < 40 || n > 150) return '40-150';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _poidsCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Poids (kg)'),
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.save_outlined),
                label: const Text('Enregistrer & synchroniser FHIR'),
                style: FilledButton.styleFrom(
                  backgroundColor: ConsultationApp.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final err = await context.read<AppProvider>().ajouterConsultation(
          patientId: widget.patient.id,
          patientNom: widget.patient.nomComplet,
          diagnostic: _diagnosticCtrl.text,
          notes: _notesCtrl.text,
          tensionSys: int.tryParse(_sysCtrl.text),
          tensionDia: int.tryParse(_diaCtrl.text),
          poids: double.tryParse(_poidsCtrl.text.replaceAll(',', '.')),
        );

    if (!mounted) return;
    setState(() => _saving = false);

    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Consultation enregistrée')),
    );
  }
}
