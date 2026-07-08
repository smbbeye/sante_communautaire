import 'package:flutter/foundation.dart';

import '../models/medicament.dart';
import '../services/medicament_service.dart';

/// Provider exposant l'état des rappels de médicaments aux écrans.
class MedicamentProvider extends ChangeNotifier {
  final MedicamentService _service;

  MedicamentProvider({MedicamentService? service})
      : _service = service ?? MedicamentService();

  List<Medicament> _rappels = [];
  bool _enChargement = false;

  List<Medicament> get rappels => _rappels;
  bool get enChargement => _enChargement;

  Future<void> charger() async {
    _enChargement = true;
    notifyListeners();
    _rappels = await _service.obtenirActifs();
    _enChargement = false;
    notifyListeners();
  }

  Future<void> ajouter(Medicament medicament) async {
    await _service.creer(medicament);
    await charger();
  }

  Future<void> basculerPris(Medicament medicament) async {
    // Mise à jour optimiste locale pour une interface réactive, puis
    // confirmation en base de données.
    final index = _rappels.indexWhere((m) => m.id == medicament.id);
    if (index != -1) {
      _rappels[index] =
          medicament.copyWith(prisAujourdHui: !medicament.prisAujourdHui);
      notifyListeners();
    }
    await _service.marquerPris(medicament.id!, !medicament.prisAujourdHui);
  }

  Future<void> supprimer(int id) async {
    await _service.supprimer(id);
    await charger();
  }
}
