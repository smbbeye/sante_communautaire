import 'package:flutter/material.dart';

import '../models/centre_sante.dart';
import '../utils/app_theme.dart';

class CentreDetailScreen extends StatelessWidget {
  final CentreSante centre;
  const CentreDetailScreen({super.key, required this.centre});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(centre.nom)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(centre.typeStructure, style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(children: [
              const Icon(Icons.location_on_outlined, size: 18, color: AppColors.grey),
              const SizedBox(width: 8),
              Expanded(child: Text(centre.adresse)),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              const Icon(Icons.access_time_outlined, size: 18, color: AppColors.grey),
              const SizedBox(width: 8),
              Text(centre.horaires),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              const Icon(Icons.phone_outlined, size: 18, color: AppColors.grey),
              const SizedBox(width: 8),
              Text(centre.telephone),
            ]),
          ],
        ),
      ),
    );
  }
}
