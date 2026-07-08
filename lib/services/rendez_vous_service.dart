import '../models/rendez_vous.dart';
import 'database_service.dart';

/// Service métier encapsulant toute la logique liée aux rendez-vous :
/// accès à la base de données + règles de gestion (ex : détection des
/// rendez-vous passés à basculer automatiquement en "terminé").
class RendezVousService {
  final DatabaseService _db;
  RendezVousService({DatabaseService? databaseService})
      : _db = databaseService ?? DatabaseService.instance;

  Future<List<RendezVous>> obtenirTous() async {
    final db = await _db.database;
    final resultats = await db.query('rendez_vous', orderBy: 'date ASC');
    return resultats.map(RendezVous.fromMap).toList();
  }

  Future<List<RendezVous>> obtenirAVenir() async {
    final tous = await obtenirTous();
    return tous.where((r) => r.statut == StatutRendezVous.aVenir).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  /// Rendez-vous terminés : constituent l'historique des consultations.
  Future<List<RendezVous>> obtenirHistorique() async {
    final tous = await obtenirTous();
    final termines = tous.where((r) => r.statut == StatutRendezVous.termine).toList();
    termines.sort((a, b) => b.date.compareTo(a.date)); // plus récent d'abord
    return termines;
  }

  Future<int> creer(RendezVous rendezVous) async {
    final db = await _db.database;
    return db.insert('rendez_vous', rendezVous.toMap()..remove('id'));
  }

  Future<int> mettreAJour(RendezVous rendezVous) async {
    final db = await _db.database;
    return db.update(
      'rendez_vous',
      rendezVous.toMap(),
      where: 'id = ?',
      whereArgs: [rendezVous.id],
    );
  }

  Future<int> annuler(int id) async {
    final db = await _db.database;
    return db.update(
      'rendez_vous',
      {'statut': StatutRendezVous.annule.name},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> terminerAvecObservations(int id, String observations) async {
    final db = await _db.database;
    return db.update(
      'rendez_vous',
      {'statut': StatutRendezVous.termine.name, 'observations': observations},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> supprimer(int id) async {
    final db = await _db.database;
    return db.delete('rendez_vous', where: 'id = ?', whereArgs: [id]);
  }

  /// Règle métier : tout rendez-vous "à venir" dont la date est dépassée
  /// depuis plus de 3 heures est automatiquement marqué "terminé" (sans
  /// observations, l'agent de santé pourra les compléter plus tard).
  Future<void> archiverRendezVousDepasses() async {
    final aVenir = await obtenirAVenir();
    final maintenant = DateTime.now();
    for (final rdv in aVenir) {
      if (maintenant.difference(rdv.date) > const Duration(hours: 3)) {
        await mettreAJour(rdv.copyWith(statut: StatutRendezVous.termine));
      }
    }
  }
}
