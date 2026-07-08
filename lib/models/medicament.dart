/// Classe métier représentant un rappel de prise de médicament.
///
/// [heure] est stockée au format "HH:mm". [dureeJours] permet de calculer
/// automatiquement la date de fin du traitement à partir de [dateDebut].
class Medicament {
  final int? id;
  final String nom;
  final String dosage; // ex: "500mg", "1 comprimé"
  final String heure; // "08:00"
  final DateTime dateDebut;
  final int dureeJours;
  final bool prisAujourdHui;

  const Medicament({
    this.id,
    required this.nom,
    required this.dosage,
    required this.heure,
    required this.dateDebut,
    required this.dureeJours,
    this.prisAujourdHui = false,
  });

  DateTime get dateFin => dateDebut.add(Duration(days: dureeJours));

  bool get traitementEnCours =>
      DateTime.now().isBefore(dateFin) &&
      DateTime.now().isAfter(dateDebut.subtract(const Duration(days: 1)));

  Medicament copyWith({
    int? id,
    String? nom,
    String? dosage,
    String? heure,
    DateTime? dateDebut,
    int? dureeJours,
    bool? prisAujourdHui,
  }) {
    return Medicament(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      dosage: dosage ?? this.dosage,
      heure: heure ?? this.heure,
      dateDebut: dateDebut ?? this.dateDebut,
      dureeJours: dureeJours ?? this.dureeJours,
      prisAujourdHui: prisAujourdHui ?? this.prisAujourdHui,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'nom': nom,
      'dosage': dosage,
      'heure': heure,
      'dateDebut': dateDebut.toIso8601String(),
      'dureeJours': dureeJours,
      'prisAujourdHui': prisAujourdHui ? 1 : 0,
    };
  }

  factory Medicament.fromMap(Map<String, Object?> map) {
    return Medicament(
      id: map['id'] as int?,
      nom: map['nom'] as String,
      dosage: map['dosage'] as String,
      heure: map['heure'] as String,
      dateDebut: DateTime.parse(map['dateDebut'] as String),
      dureeJours: map['dureeJours'] as int,
      prisAujourdHui: (map['prisAujourdHui'] as int? ?? 0) == 1,
    );
  }
}
