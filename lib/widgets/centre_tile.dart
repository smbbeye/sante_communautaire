import 'package:flutter/material.dart';

import '../models/centre_sante.dart';
import '../utils/app_theme.dart';

class CentreTile extends StatelessWidget {
  final CentreSante centre;
  final double distanceKm;
  final VoidCallback onTap;

  const CentreTile({
    super.key,
    required this.centre,
    required this.distanceKm,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      key: Key('centre_${centre.id}'),
      child: ListTile(
        onTap: onTap,
        leading: const CircleAvatar(
          backgroundColor: AppColors.light,
          child: Icon(Icons.local_hospital, color: AppColors.accent),
        ),
        title: Text(centre.nom, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${distanceKm.toStringAsFixed(1)} km - ${centre.horaires}'),
        trailing: const Icon(Icons.chevron_right, color: AppColors.grey),
      ),
    );
  }
}
