import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'navigation/app_router.dart';
import 'providers/centre_provider.dart';
import 'providers/conseil_provider.dart';
import 'providers/medicament_provider.dart';
import 'providers/rendez_vous_provider.dart';
import 'services/donnees_demo_service.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR');
  await DonneesDemoService.initialiserSiNecessaire();
  runApp(const SanteCommunautaireApp());
}

/// Racine de l'application : déclare les Providers (gestion d'état) au
/// sommet de l'arbre de widgets, afin qu'ils soient accessibles depuis
/// n'importe quel écran via `context.watch` / `context.read`.
class SanteCommunautaireApp extends StatelessWidget {
  const SanteCommunautaireApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ConseilProvider()),
        ChangeNotifierProvider(create: (_) => RendezVousProvider()),
        ChangeNotifierProvider(create: (_) => MedicamentProvider()),
        ChangeNotifierProvider(create: (_) => CentreProvider()),
      ],
      child: MaterialApp(
        title: 'Santé Communautaire',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        initialRoute: AppRoutes.accueil,
        onGenerateRoute: AppRouter.genererRoute,
      ),
    );
  }
}
