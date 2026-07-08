import '../models/medicament.dart';
import 'database_service.dart';
import 'notification_service.dart';

/// Service métier pour la gestion des rappels de médicaments : accès aux
/// données + programmation des notifications locales associées.
class MedicamentService {
  final DatabaseService _db;
  final NotificationService _notifications;

  MedicamentService({
    DatabaseService? databaseService,
    NotificationService? notificationService,
  })  : _db = databaseService ?? DatabaseService.instance,
        _notifications = notificationService ?? NotificationService.instance;

  Future<List<Medicament>> obtenirTous() async {
    final db = await _db.database;
    final resultats = await db.query('medicaments', orderBy: 'heure ASC');
    return resultats.map(Medicament.fromMap).toList();
  }

  /// Traitements encore actifs aujourd'hui, triés par heure de prise.
  Future<List<Medicament>> obtenirActifs() async {
    final tous = await obtenirTous();
    final actifs = tous.where((m) => m.traitementEnCours).toList();
    actifs.sort((a, b) => a.heure.compareTo(b.heure));
    return actifs;
  }

  Future<int> creer(Medicament medicament) async {
    final db = await _db.database;
    final id = await db.insert('medicaments', medicament.toMap()..remove('id'));
    await _notifications.programmerRappelMedicament(
      id: id,
      nom: medicament.nom,
      dosage: medicament.dosage,
      heure: medicament.heure,
    );
    return id;
  }

  Future<int> marquerPris(int id, bool pris) async {
    final db = await _db.database;
    return db.update(
      'medicaments',
      {'prisAujourdHui': pris ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> supprimer(int id) async {
    final db = await _db.database;
    await _notifications.annulerRappel(id);
    return db.delete('medicaments', where: 'id = ?', whereArgs: [id]);
  }

  /// Réinitialise le suivi journalier (à appeler une fois par jour, par
  /// exemple au premier lancement de l'application après minuit).
  Future<void> reinitialiserSuiviJournalier() async {
    final db = await _db.database;
    await db.update('medicaments', {'prisAujourdHui': 0});
  }
}
