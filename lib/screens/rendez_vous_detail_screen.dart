import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/rendez_vous.dart';
import '../providers/rendez_vous_provider.dart';
import '../utils/app_theme.dart';

class RendezVousDetailScreen extends StatelessWidget {
  final RendezVous rendezVous;
  const RendezVousDetailScreen({super.key, required this.rendezVous});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Détail du rendez-vous')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(rendezVous.centreNom,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('${rendezVous.date.day}/${rendezVous.date.month}/${rendezVous.date.year} '
                'à ${rendezVous.date.hour.toString().padLeft(2, '0')}h'
                '${rendezVous.date.minute.toString().padLeft(2, '0')}'),
            const SizedBox(height: 8),
            Text('Motif : ${rendezVous.motif}', style: const TextStyle(color: AppColors.accentDark)),
            const SizedBox(height: 8),
            Text('Statut : ${rendezVous.statut.libelle}'),
            if (rendezVous.observations != null) ...[
              const SizedBox(height: 16),
              const Text('Observations', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(rendezVous.observations!),
            ],
            const Spacer(),
            if (rendezVous.statut == StatutRendezVous.aVenir)
              OutlinedButton(
                onPressed: () async {
                  await context.read<RendezVousProvider>().annuler(rendezVous.id!);
                  if (context.mounted) Navigator.of(context).pop();
                },
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                child: const Text('Annuler ce rendez-vous'),
              ),
          ],
        ),
      ),
    );
  }
}
