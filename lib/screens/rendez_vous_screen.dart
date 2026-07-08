import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../navigation/app_router.dart';
import '../providers/rendez_vous_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/rendez_vous_tile.dart';

/// Écran 2 — Liste des rendez-vous à venir + accès à l'historique récent.
class RendezVousScreen extends StatefulWidget {
  const RendezVousScreen({super.key});

  @override
  State<RendezVousScreen> createState() => _RendezVousScreenState();
}

class _RendezVousScreenState extends State<RendezVousScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RendezVousProvider>().charger();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RendezVousProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Mes rendez-vous')),
      bottomNavigationBar: const AppBottomNav(indexActif: 1),
      body: RefreshIndicator(
        onRefresh: () => context.read<RendezVousProvider>().charger(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ElevatedButton.icon(
              onPressed: () => Navigator.of(context).pushNamed(AppRoutes.nouveauRendezVous),
              icon: const Icon(Icons.add),
              label: const Text('Nouveau rendez-vous'),
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            ),
            const SizedBox(height: 20),
            const Text('À venir', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (provider.enChargement)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (provider.aVenir.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text('Aucun rendez-vous à venir.', style: TextStyle(color: AppColors.grey)),
              )
            else
              ...provider.aVenir.map((rdv) => RendezVousTile(
                    rendezVous: rdv,
                    onTap: () => Navigator.of(context)
                        .pushNamed(AppRoutes.detailRendezVous, arguments: rdv),
                  )),
          ],
        ),
      ),
    );
  }
}
