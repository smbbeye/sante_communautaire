import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Service d'accès à la base de données locale SQLite (sqflite).
///
/// Implémenté en singleton : une seule connexion à la base est ouverte pour
/// toute l'application, et réutilisée par les différents services métier.
/// C'est la seule classe qui exécute du SQL — les autres services passent
/// systématiquement par elle.
class DatabaseService {
  DatabaseService._interne();
  static final DatabaseService instance = DatabaseService._interne();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final cheminBase = await getDatabasesPath();
    final chemin = join(cheminBase, 'sante_communautaire.db');

    return openDatabase(
      chemin,
      version: 1,
      onCreate: _creerSchema,
    );
  }

  Future<void> _creerSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE utilisateurs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        age INTEGER NOT NULL,
        sexe TEXT NOT NULL,
        localisation TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'patient'
      )
    ''');

    await db.execute('''
      CREATE TABLE centres_sante (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        adresse TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        typeStructure TEXT NOT NULL,
        horaires TEXT NOT NULL,
        telephone TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE rendez_vous (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        centreSanteId INTEGER NOT NULL,
        centreNom TEXT NOT NULL,
        date TEXT NOT NULL,
        motif TEXT NOT NULL,
        statut TEXT NOT NULL DEFAULT 'aVenir',
        observations TEXT,
        FOREIGN KEY (centreSanteId) REFERENCES centres_sante (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE medicaments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        dosage TEXT NOT NULL,
        heure TEXT NOT NULL,
        dateDebut TEXT NOT NULL,
        dureeJours INTEGER NOT NULL,
        prisAujourdHui INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE conseils_sante (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titre TEXT NOT NULL,
        theme TEXT NOT NULL,
        contenu TEXT NOT NULL,
        dateAjout TEXT NOT NULL
      )
    ''');

    // Index utiles pour accélérer les tris/recherches les plus fréquents.
    await db.execute('CREATE INDEX idx_rdv_date ON rendez_vous (date)');
    await db.execute('CREATE INDEX idx_rdv_statut ON rendez_vous (statut)');
    await db.execute('CREATE INDEX idx_medic_heure ON medicaments (heure)');
  }

  Future<void> fermer() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
