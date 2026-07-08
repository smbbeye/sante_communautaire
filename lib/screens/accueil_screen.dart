import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../navigation/app_router.dart';
import '../providers/conseil_provider.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/conseil_card.dart';

/// Écran 1 — Accueil : conseils de santé du jour + barre de recherche.
class AccueilScreen extends StatefulWidget {
  const AccueilScreen({super.key});

  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
  @override
  void initState() {
    super.initState();
    // Chargement des données après le premier frame, via le Provider.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ConseilProvider>().charger();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ConseilProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Santé Communautaire')),
      bottomNavigationBar: const AppBottomNav(indexActif: 0),
      body: RefreshIndicator(
        onRefresh: () => context.read<ConseilProvider>().charger(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: 'Rechercher un conseil, un centre...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (valeur) => context.read<ConseilProvider>().rechercher(valeur),
            ),
            const SizedBox(height: 20),
            const Text('Conseils du jour',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            if (provider.enChargement)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (provider.conseils.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: Text('Aucun conseil trouvé.')),
              )
            else
              ...provider.conseils.map((conseil) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ConseilCard(
                      conseil: conseil,
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRoutes.detailConseil,
                        arguments: conseil,
                      ),
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}
