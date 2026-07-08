import 'package:flutter/foundation.dart';

import '../models/centre_sante.dart';
import '../services/centre_service.dart';


const double _latitudeParDefaut = 14.6928;
const double _longitudeParDefaut = -17.4467;


class CentreProvider extends ChangeNotifier {
  final CentreService _service;

  CentreProvider({CentreService? service})
      : _service = service ?? CentreService();

  List<CentreSante> _centres = [];
  bool _enChargement = false;

  List<CentreSante> get centres => _centres;
  bool get enChargement => _enChargement;

  Future<void> charger({double? latitude, double? longitude}) async {
    _enChargement = true;
    notifyListeners();
    _centres = await _service.obtenirTriesParDistance(
      latitude ?? _latitudeParDefaut,
      longitude ?? _longitudeParDefaut,
    );
    _enChargement = false;
    notifyListeners();
  }
}
