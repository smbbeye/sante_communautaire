import 'package:flutter/material.dart';

import '../navigation/app_router.dart';

/// Barre de navigation basse partagée par les 5 écrans principaux.
///
/// Widget "bête" (stateless) : il ne connaît que l'index courant et se
/// contente de déclencher la navigation ; il ne contient aucune logique
/// métier, conformément à la séparation des responsabilités du modèle MVC.
class AppBottomNav extends StatelessWidget {
  final int indexActif;

  const AppBottomNav({super.key, required this.indexActif});

  static const _routes = [
    AppRoutes.accueil,
    AppRoutes.rendezVous,
    AppRoutes.rappels,
    AppRoutes.centres,
    AppRoutes.historique,
  ];

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: indexActif,
      onTap: (index) {
        if (index == indexActif) return;
        Navigator.of(context).pushReplacementNamed(_routes[index]);
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Accueil'),
        BottomNavigationBarItem(icon: Icon(Icons.event_outlined), label: 'RDV'),
        BottomNavigationBarItem(icon: Icon(Icons.alarm_outlined), label: 'Rappels'),
        BottomNavigationBarItem(icon: Icon(Icons.local_hospital_outlined), label: 'Centres'),
        BottomNavigationBarItem(icon: Icon(Icons.history_outlined), label: 'Historique'),
      ],
    );
  }
}
