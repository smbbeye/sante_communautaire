import 'package:flutter/material.dart';

import '../models/conseil_sante.dart';
import '../utils/app_theme.dart';

class ConseilDetailScreen extends StatelessWidget {
  final ConseilSante conseil;
  const ConseilDetailScreen({super.key, required this.conseil});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(conseil.theme)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(conseil.titre,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Conseil communautaire',
                style: const TextStyle(color: AppColors.grey)),
            const SizedBox(height: 20),
            Text(conseil.contenu, style: const TextStyle(fontSize: 16, height: 1.5)),
          ],
        ),
      ),
    );
  }
}
