import 'package:flutter/material.dart';

import '../models/medicament.dart';
import '../utils/app_theme.dart';

class RappelTile extends StatelessWidget {
  final Medicament medicament;
  final ValueChanged<bool?> onChangerPris;

  const RappelTile({
    super.key,
    required this.medicament,
    required this.onChangerPris,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      key: Key('medicament_${medicament.id}'),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.light,
          child: Text(medicament.heure,
              style: const TextStyle(fontSize: 11, color: AppColors.accentDark)),
        ),
        title: Text(medicament.nom,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${medicament.dosage} - après repas'),
        trailing: Checkbox(
          value: medicament.prisAujourdHui,
          activeColor: AppColors.accent,
          onChanged: onChangerPris,
        ),
      ),
    );
  }
}
