import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/rendez_vous.dart';
import '../utils/app_theme.dart';

class RendezVousTile extends StatelessWidget {
  final RendezVous rendezVous;
  final VoidCallback? onTap;

  const RendezVousTile({super.key, required this.rendezVous, this.onTap});

  @override
  Widget build(BuildContext context) {
    final format = DateFormat("d MMMM yyyy - HH'h'mm", 'fr_FR');
    return Card(
      key: Key('rdv_${rendezVous.id}'),
      child: ListTile(
        onTap: onTap,
        title: Text(rendezVous.centreNom,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(_formatDateSure(format, rendezVous.date),
                style: const TextStyle(color: AppColors.grey)),
            Text(rendezVous.motif,
                style: const TextStyle(color: AppColors.accent)),
          ],
        ),
        trailing: _badgeStatut(rendezVous.statut),
      ),
    );
  }

  String _formatDateSure(DateFormat format, DateTime date) {
    try {
      return format.format(date);
    } catch (_) {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  Widget _badgeStatut(StatutRendezVous statut) {
    Color couleur;
    switch (statut) {
      case StatutRendezVous.aVenir:
        couleur = AppColors.accent;
        break;
      case StatutRendezVous.termine:
        couleur = AppColors.grey;
        break;
      case StatutRendezVous.annule:
        couleur = Colors.redAccent;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(statut.libelle,
          style: TextStyle(color: couleur, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}
