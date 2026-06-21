import 'package:consultation_medicale/models/rendez_vous.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class RdvCard extends StatelessWidget {
  const RdvCard({
    super.key,
    required this.rdv,
    this.onTap,
    this.onStatusChange,
  });

  final RendezVous rdv;
  final VoidCallback? onTap;
  final ValueChanged<StatutRdv>? onStatusChange;

  @override
  Widget build(BuildContext context) {
    final time = DateFormat('HH:mm').format(rdv.dateHeure);
    final date = DateFormat('d MMM yyyy', 'fr_FR').format(rdv.dateHeure);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: rdv.statut.couleur.withValues(alpha: 0.25)),
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Container(
                  width: 5,
                  decoration: BoxDecoration(
                    color: rdv.statut.couleur,
                    borderRadius: const BorderRadius.horizontal(left: Radius.circular(18)),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(time,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 18)),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: rdv.statut.couleur.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                rdv.statut.label,
                                style: TextStyle(
                                  color: rdv.statut.couleur,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (rdv.estSynchronise) ...[
                              const Spacer(),
                              Icon(Icons.cloud_done, size: 16, color: Colors.green.shade600),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(rdv.patientNom,
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text(rdv.motif, style: TextStyle(color: Colors.grey.shade600)),
                        Text('$date · ${rdv.lieu}',
                            style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                        if (onStatusChange != null && rdv.statut != StatutRdv.termine) ...[
                          const SizedBox(height: 8),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: StatutRdv.values
                                  .where((s) => s != rdv.statut)
                                  .map(
                                    (s) => Padding(
                                      padding: const EdgeInsets.only(right: 6),
                                      child: ActionChip(
                                        label: Text(s.label, style: const TextStyle(fontSize: 11)),
                                        onPressed: () => onStatusChange!(s),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
