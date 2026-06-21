import 'package:consultation_medicale/models/consultation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ConsultationCard extends StatelessWidget {
  const ConsultationCard({super.key, required this.consultation});

  final Consultation consultation;

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('d MMM yyyy · HH:mm', 'fr_FR').format(consultation.date);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: consultation.gravite.couleur.withValues(alpha: 0.25)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  consultation.diagnostic,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: consultation.gravite.couleur.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  consultation.gravite.label,
                  style: TextStyle(
                    color: consultation.gravite.couleur,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(date, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
          if (consultation.tensionFormatted != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.monitor_heart_outlined, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(consultation.tensionFormatted!),
                if (consultation.poids != null) ...[
                  const SizedBox(width: 12),
                  Icon(Icons.scale_outlined, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text('${consultation.poids} kg'),
                ],
              ],
            ),
          ],
          if (consultation.notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(consultation.notes, style: TextStyle(color: Colors.grey.shade700)),
          ],
          if (consultation.estSynchronisee)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Icon(Icons.cloud_done, size: 14, color: Colors.green.shade600),
                  const SizedBox(width: 4),
                  Text('Synchronisé FHIR',
                      style: TextStyle(color: Colors.green.shade700, fontSize: 11)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
