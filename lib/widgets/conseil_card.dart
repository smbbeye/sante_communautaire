import 'package:flutter/material.dart';

import '../models/conseil_sante.dart';
import '../utils/app_theme.dart';

/// Affiche une fiche de conseil de santé sous forme de carte.
/// Widget "présentation pure" : il reçoit ses données en paramètre et ne
/// fait aucun accès aux données lui-même.
class ConseilCard extends StatelessWidget {
  final ConseilSante conseil;
  final VoidCallback onTap;

  const ConseilCard({super.key, required this.conseil, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      key: Key('conseil_${conseil.id}'),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.health_and_safety_outlined,
                    color: AppColors.accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(conseil.titre,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(conseil.theme,
                        style: const TextStyle(color: AppColors.grey, fontSize: 12)),
                    const SizedBox(height: 4),
                    const Text('Lire >',
                        style: TextStyle(color: AppColors.accent, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
