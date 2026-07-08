import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../navigation/app_router.dart';
import '../providers/medicament_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/rappel_tile.dart';

/// Écran 3 — Rappels de médicaments du jour.
class RappelsScreen extends StatefulWidget {
  const RappelsScreen({super.key});

  @override
  State<RappelsScreen> createState() => _RappelsScreenState();
}

class _RappelsScreenState extends State<RappelsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MedicamentProvider>().charger();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MedicamentProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Rappels de médicaments')),
      bottomNavigationBar: const AppBottomNav(indexActif: 2),
      body: RefreshIndicator(
        onRefresh: () => context.read<MedicamentProvider>().charger(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ElevatedButton.icon(
              onPressed: () => Navigator.of(context).pushNamed(AppRoutes.nouveauRappel),
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un rappel'),
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            ),
            const SizedBox(height: 20),
            if (provider.enChargement)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (provider.rappels.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text('Aucun rappel actif pour le moment.', style: TextStyle(color: AppColors.grey)),
              )
            else
              ...provider.rappels.map((m) => RappelTile(
                    medicament: m,
                    onChangerPris: (_) => context.read<MedicamentProvider>().basculerPris(m),
                  )),
          ],
        ),
      ),
    );
  }
}
