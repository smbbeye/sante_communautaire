import '../models/conseil_sante.dart';
import 'database_service.dart';

/// Service métier pour la consultation des fiches de conseils de santé.
class ConseilService {
  final DatabaseService _db;
  ConseilService({DatabaseService? databaseService})
      : _db = databaseService ?? DatabaseService.instance;

  Future<List<ConseilSante>> obtenirTous() async {
    final db = await _db.database;
    final resultats = await db.query('conseils_sante', orderBy: 'dateAjout DESC');
    return resultats.map(ConseilSante.fromMap).toList();
  }

  Future<List<ConseilSante>> rechercher(String motCle) async {
    final db = await _db.database;
    final resultats = await db.query(
      'conseils_sante',
      where: 'titre LIKE ? OR theme LIKE ? OR contenu LIKE ?',
      whereArgs: ['%$motCle%', '%$motCle%', '%$motCle%'],
      orderBy: 'dateAjout DESC',
    );
    return resultats.map(ConseilSante.fromMap).toList();
  }

  Future<int> ajouter(ConseilSante conseil) async {
    final db = await _db.database;
    return db.insert('conseils_sante', conseil.toMap()..remove('id'));
  }
}
