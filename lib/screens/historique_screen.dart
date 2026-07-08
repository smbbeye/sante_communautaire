import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/rendez_vous_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/rendez_vous_tile.dart';

/// Écran 5 — Historique des consultations (rendez-vous terminés).
class HistoriqueScreen extends StatefulWidget {
  const HistoriqueScreen({super.key});

  @override
  State<HistoriqueScreen> createState() => _HistoriqueScreenState();
}

class _HistoriqueScreenState extends State<HistoriqueScreen> {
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
      appBar: AppBar(title: const Text('Historique')),
      bottomNavigationBar: const AppBottomNav(indexActif: 4),
      body: RefreshIndicator(
        onRefresh: () => context.read<RendezVousProvider>().charger(),
        child: provider.enChargement
            ? const Center(child: CircularProgressIndicator())
            : provider.historique.isEmpty
                ? const Center(
                    child: Text('Aucune consultation enregistrée.',
                        style: TextStyle(color: AppColors.grey)))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.historique.length,
                    itemBuilder: (context, index) =>
                        RendezVousTile(rendezVous: provider.historique[index]),
                  ),
      ),
    );
  }
}
