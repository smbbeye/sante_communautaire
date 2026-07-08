import 'package:flutter/foundation.dart';

import '../models/rendez_vous.dart';
import '../services/rendez_vous_service.dart';

/// Provider exposant l'état des rendez-vous aux écrans.
///
/// Un écran ne parle jamais directement à [RendezVousService] : il observe
/// ce provider (via `context.watch` / `Consumer`) et appelle ses méthodes,
/// qui se chargent d'appeler le service puis de notifier les widgets.
class RendezVousProvider extends ChangeNotifier {
  final RendezVousService _service;

  RendezVousProvider({RendezVousService? service})
      : _service = service ?? RendezVousService();

  List<RendezVous> _aVenir = [];
  List<RendezVous> _historique = [];
  bool _enChargement = false;
  String? _erreur;

  List<RendezVous> get aVenir => _aVenir;
  List<RendezVous> get historique => _historique;
  bool get enChargement => _enChargement;
  String? get erreur => _erreur;

  Future<void> charger() async {
    _enChargement = true;
    _erreur = null;
    notifyListeners();
    try {
      await _service.archiverRendezVousDepasses();
      _aVenir = await _service.obtenirAVenir();
      _historique = await _service.obtenirHistorique();
    } catch (e) {
      _erreur = "Impossible de charger les rendez-vous.";
    } finally {
      _enChargement = false;
      notifyListeners();
    }
  }

  Future<void> ajouter(RendezVous rendezVous) async {
    await _service.creer(rendezVous);
    await charger();
  }

  Future<void> annuler(int id) async {
    await _service.annuler(id);
    await charger();
  }

  Future<void> terminerAvecObservations(int id, String observations) async {
    await _service.terminerAvecObservations(id, observations);
    await charger();
  }
}
