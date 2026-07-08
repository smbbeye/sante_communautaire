import 'package:flutter/material.dart';

import '../models/conseil_sante.dart';
import '../models/rendez_vous.dart';
import '../screens/accueil_screen.dart';
import '../screens/centre_detail_screen.dart';
import '../screens/centres_screen.dart';
import '../screens/conseil_detail_screen.dart';
import '../screens/historique_screen.dart';
import '../screens/nouveau_rappel_screen.dart';
import '../screens/nouveau_rendez_vous_screen.dart';
import '../screens/rappels_screen.dart';
import '../screens/rendez_vous_detail_screen.dart';
import '../screens/rendez_vous_screen.dart';
import '../models/centre_sante.dart';

/// Centralise tous les noms de routes de l'application : évite les chaînes
/// de caractères éparpillées dans les écrans et facilite la maintenance.
class AppRoutes {
  static const accueil = '/';
  static const rendezVous = '/rendez-vous';
  static const nouveauRendezVous = '/rendez-vous/nouveau';
  static const detailRendezVous = '/rendez-vous/detail';
  static const rappels = '/rappels';
  static const nouveauRappel = '/rappels/nouveau';
  static const centres = '/centres';
  static const detailCentre = '/centres/detail';
  static const historique = '/historique';
  static const detailConseil = '/conseils/detail';
}

/// Génère les routes de l'application à partir de [RouteSettings], en
/// transmettant les arguments typés attendus par chaque écran de détail.
class AppRouter {
  static Route<dynamic> genererRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.accueil:
        return _page(const AccueilScreen());
      case AppRoutes.rendezVous:
        return _page(const RendezVousScreen());
      case AppRoutes.nouveauRendezVous:
        return _page(const NouveauRendezVousScreen());
      case AppRoutes.detailRendezVous:
        final rdv = settings.arguments as RendezVous;
        return _page(RendezVousDetailScreen(rendezVous: rdv));
      case AppRoutes.rappels:
        return _page(const RappelsScreen());
      case AppRoutes.nouveauRappel:
        return _page(const NouveauRappelScreen());
      case AppRoutes.centres:
        return _page(const CentresScreen());
      case AppRoutes.detailCentre:
        final centre = settings.arguments as CentreSante;
        return _page(CentreDetailScreen(centre: centre));
      case AppRoutes.historique:
        return _page(const HistoriqueScreen());
      case AppRoutes.detailConseil:
        final conseil = settings.arguments as ConseilSante;
        return _page(ConseilDetailScreen(conseil: conseil));
      default:
        return _page(Scaffold(
          body: Center(child: Text('Route inconnue : ${settings.name}')),
        ));
    }
  }

  static MaterialPageRoute _page(Widget child) {
    return MaterialPageRoute(builder: (_) => child);
  }
}
