import '../models/centre_sante.dart';
import 'database_service.dart';

/// Service métier pour la recherche des centres de santé.
class CentreService {
  final DatabaseService _db;
  CentreService({DatabaseService? databaseService})
      : _db = databaseService ?? DatabaseService.instance;

  Future<List<CentreSante>> obtenirTous() async {
    final db = await _db.database;
    final resultats = await db.query('centres_sante', orderBy: 'nom ASC');
    return resultats.map(CentreSante.fromMap).toList();
  }

  /// Retourne les centres triés du plus proche au plus éloigné par
  /// rapport à une position donnée (latitude/longitude de l'utilisateur).
  Future<List<CentreSante>> obtenirTriesParDistance(
      double latitude, double longitude) async {
    final centres = await obtenirTous();
    centres.sort((a, b) => a
        .distanceKm(latitude, longitude)
        .compareTo(b.distanceKm(latitude, longitude)));
    return centres;
  }

  Future<int> ajouter(CentreSante centre) async {
    final db = await _db.database;
    return db.insert('centres_sante', centre.toMap()..remove('id'));
  }
}
