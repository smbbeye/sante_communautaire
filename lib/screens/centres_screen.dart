import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../navigation/app_router.dart';
import '../providers/centre_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/centre_tile.dart';

/// Écran 4 — Liste des centres de santé les plus proches.
///
/// Volontairement présenté en liste (et non en carte interactive) afin de
/// rester utilisable sur des téléphones sans GPS précis ou en cas de
/// connectivité faible, conformément aux exigences non fonctionnelles.
class CentresScreen extends StatefulWidget {
  const CentresScreen({super.key});

  @override
  State<CentresScreen> createState() => _CentresScreenState();
}

class _CentresScreenState extends State<CentresScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CentreProvider>().charger();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CentreProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Centres de santé proches')),
      bottomNavigationBar: const AppBottomNav(indexActif: 3),
      body: RefreshIndicator(
        onRefresh: () => context.read<CentreProvider>().charger(),
        child: provider.enChargement
            ? const Center(child: CircularProgressIndicator())
            : provider.centres.isEmpty
                ? const Center(child: Text('Aucun centre trouvé.', style: TextStyle(color: AppColors.grey)))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.centres.length,
                    itemBuilder: (context, index) {
                      final centre = provider.centres[index];
                      return CentreTile(
                        centre: centre,
                        distanceKm: centre.distanceKm(14.6928, -17.4467),
                        onTap: () => Navigator.of(context)
                            .pushNamed(AppRoutes.detailCentre, arguments: centre),
                      );
                    },
                  ),
      ),
    );
  }
}
