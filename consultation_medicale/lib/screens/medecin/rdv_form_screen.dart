import 'package:consultation_medicale/app.dart';
import 'package:consultation_medicale/models/patient.dart';
import 'package:consultation_medicale/providers/app_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RdvFormScreen extends StatefulWidget {
  const RdvFormScreen({super.key, required this.patient});

  final Patient patient;

  @override
  State<RdvFormScreen> createState() => _RdvFormScreenState();
}

class _RdvFormScreenState extends State<RdvFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _motifCtrl = TextEditingController();
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 0);
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prendre rendez-vous'),
        backgroundColor: ConsultationApp.secondary,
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
                  leading: const Icon(Icons.person_pin_circle_outlined),
                  title: Text(widget.patient.nomComplet),
                  subtitle: const Text('Patient sélectionné'),
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                tileColor: Colors.white,
                leading: const Icon(Icons.calendar_today),
                title: const Text('Date'),
                subtitle: Text(
                  '${_date.day.toString().padLeft(2, '0')}/${_date.month.toString().padLeft(2, '0')}/${_date.year}',
                ),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) setState(() => _date = picked);
                },
              ),
              const SizedBox(height: 8),
              ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                tileColor: Colors.white,
                leading: const Icon(Icons.access_time),
                title: const Text('Heure'),
                subtitle: Text(_time.format(context)),
                onTap: () async {
                  final picked = await showTimePicker(context: context, initialTime: _time);
                  if (picked != null) setState(() => _time = picked);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _motifCtrl,
                decoration: const InputDecoration(
                  labelText: 'Motif de consultation *',
                  hintText: 'Ex: Suivi tension, bilan annuel…',
                ),
                validator: (v) =>
                    v == null || v.trim().length < 3 ? 'Minimum 3 caractères' : null,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.notifications_active_outlined, color: Colors.blue),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Un rappel sera programmé 30 min avant le RDV',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.event_available),
                label: const Text('Confirmer le rendez-vous'),
                style: FilledButton.styleFrom(
                  backgroundColor: ConsultationApp.secondary,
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

    final dateHeure = DateTime(
      _date.year,
      _date.month,
      _date.day,
      _time.hour,
      _time.minute,
    );

    final err = await context.read<AppProvider>().ajouterRdv(
          patientId: widget.patient.id,
          patientNom: widget.patient.nomComplet,
          dateHeure: dateHeure,
          motif: _motifCtrl.text,
        );

    if (!mounted) return;
    setState(() => _saving = false);

    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Rendez-vous créé — rappel programmé')),
    );
  }
}
