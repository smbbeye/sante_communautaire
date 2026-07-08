import 'package:flutter/foundation.dart';

import '../models/conseil_sante.dart';
import '../services/conseil_service.dart';

/// Provider exposant l'état des conseils de santé et de la recherche.
class ConseilProvider extends ChangeNotifier {
  final ConseilService _service;

  ConseilProvider({ConseilService? service})
      : _service = service ?? ConseilService();

  List<ConseilSante> _conseils = [];
  String _termeRecherche = '';
  bool _enChargement = false;

  List<ConseilSante> get conseils => _conseils;
  String get termeRecherche => _termeRecherche;
  bool get enChargement => _enChargement;

  Future<void> charger() async {
    _enChargement = true;
    notifyListeners();
    _conseils = await _service.obtenirTous();
    _enChargement = false;
    notifyListeners();
  }

  Future<void> rechercher(String motCle) async {
    _termeRecherche = motCle;
    notifyListeners();
    _conseils = motCle.trim().isEmpty
        ? await _service.obtenirTous()
        : await _service.rechercher(motCle.trim());
    notifyListeners();
  }
}
